#!/bin/bash
set -Eeuo pipefail

# Report the failing line and exit code without exposing command arguments.
trap 'rc=$?; echo "ERROR: Tooling user-data failed at line $LINENO (exit $rc)." >&2; exit "$rc"' ERR

exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "Starting Project 17 Tooling application configuration..."

# Non-secret database and EFS values supplied by Terraform.
DB_HOST="${db_host}"
DB_NAME="${db_name}"
DB_SECRET_ARN="${db_secret_arn}"
AWS_REGION="${aws_region}"

EFS_ID="${efs_id}"
EFS_ACCESS_POINT="${efs_access_point}"

# Install Apache, PHP and the application dependencies.
echo "STEP: Starting package index update."
apt-get update
echo "STEP: Package index update completed."

DEBIAN_FRONTEND=noninteractive apt-get install -y \
    apache2 \
    libapache2-mod-php \
    php \
    php-mysql \
    default-mysql-client \
    curl \
    unzip \
    openssl \
    git \
    python3 \
    util-linux \
    jq

# Install AWS CLI v2 using the same method as the WordPress instance.
echo "STEP: AWS CLI download starting."
curl -fsSL \
    "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
    -o "/tmp/awscliv2.zip"
echo "STEP: AWS CLI download completed."

echo "STEP: AWS CLI archive extraction starting."
unzip -q /tmp/awscliv2.zip -d /tmp
echo "STEP: AWS CLI archive extraction completed."

echo "STEP: AWS CLI installation starting."
/tmp/aws/install
echo "STEP: AWS CLI installation completed."

rm -rf /tmp/aws /tmp/awscliv2.zip
echo "STEP: AWS CLI temporary files removed."

aws --version
echo "STEP: AWS CLI version verification completed."

# Retrieve database credentials securely from AWS Secrets Manager.
DB_SECRET_JSON="$(aws secretsmanager get-secret-value \
    --secret-id "$DB_SECRET_ARN" \
    --region "$AWS_REGION" \
    --query SecretString \
    --output text)"

DB_USER="$(jq -er '.username' <<< "$DB_SECRET_JSON")"
DB_PASSWORD="$(jq -er '.password' <<< "$DB_SECRET_JSON")"

if [[ -z "$DB_USER" || -z "$DB_PASSWORD" ]]; then
    echo "ERROR: Database credentials were not retrieved successfully."
    exit 1
fi

unset DB_SECRET_JSON
export DB_HOST DB_NAME DB_USER DB_PASSWORD

# Install the Amazon EFS mount helper.
curl -fsSL \
    https://amazon-efs-utils.aws.com/efs-utils-installer.sh \
    -o /tmp/efs-utils-installer.sh

bash /tmp/efs-utils-installer.sh --install

mount.efs --version

# Prepare the shared Tooling web directory.
install -d -m 0755 /var/www

# Configure the Tooling EFS access point.
if ! grep -qF "$EFS_ID:/ /var/www efs" /etc/fstab; then
    printf '%s\n' \
        "$EFS_ID:/ /var/www efs _netdev,tls,accesspoint=$EFS_ACCESS_POINT 0 0" \
        >> /etc/fstab
fi

# Retry the EFS mount while the mount target becomes available.
for attempt in $(seq 1 12); do
    if mount /var/www && mountpoint -q /var/www; then
        echo "EFS successfully mounted at /var/www."
        break
    fi

    echo "EFS mount attempt $attempt failed; retrying..."
    sleep 10
done

# Stop user-data execution if EFS did not mount successfully.
mountpoint -q /var/www

# Use a shared lock so multiple ASG instances do not deploy
# the application into EFS simultaneously.
exec 9>/var/www/.project17-tooling-deploy.lock
flock -x 9

if [ ! -f /var/www/.project17-tooling-ready ]; then

    echo "Downloading the Project 17 Tooling application..."

    git clone --depth 1 \
        https://github.com/samuel-systems-eng/tooling.git \
        /tmp/project17-tooling

      # Initialise the Tooling database schema if it is not already present.
      # The EFS deployment lock prevents concurrent first-time imports.
      umask 077
      MYSQL_CNF="$(mktemp /run/project17-mysql-XXXXXX.cnf)"
      SCHEMA_SQL="$(mktemp /run/project17-tooling-schema-XXXXXX.sql)"
      export MYSQL_CNF SCHEMA_SQL
      trap 'rm -f "$MYSQL_CNF" "$SCHEMA_SQL"' EXIT

      # Create a temporary MySQL client configuration.
      # This avoids exposing the database password in process arguments.
      python3 - <<'PY'
from pathlib import Path
import os

def quote_option(value):
    value = value.replace("\\", "\\\\").replace('"', '\\"')
    value = value.replace("\n", "\\n").replace("\r", "\\r")
    return '"' + value + '"'

config = [
    "[client]",
    "host=" + quote_option(os.environ["DB_HOST"]),
    "user=" + quote_option(os.environ["DB_USER"]),
    "password=" + quote_option(os.environ["DB_PASSWORD"]),
    "port=3306",
]

Path(os.environ["MYSQL_CNF"]).write_text("\n".join(config) + "\n")
PY

      # Allow RDS time to accept connections before checking the schema.
      DB_READY=false
      for attempt in {1..18}; do
          if mysql --defaults-extra-file="$MYSQL_CNF" \
              --batch --skip-column-names "$DB_NAME" \
              -e "SELECT 1;" >/dev/null 2>&1; then
              DB_READY=true
              break
          fi

          echo "Waiting for the RDS database connection (attempt $attempt of 18)..."
          sleep 10
      done

      if [[ "$DB_READY" != "true" ]]; then
          echo "ERROR: RDS did not accept a database connection within three minutes."
          exit 1
      fi

      TABLE_EXISTS="$(mysql --defaults-extra-file="$MYSQL_CNF" \
          --batch --skip-column-names "$DB_NAME" \
          -e "SHOW TABLES LIKE 'users';")"

      if [[ "$TABLE_EXISTS" != "users" ]]; then
          echo "Tooling users table not found; importing database schema."

          # Exclude the repository's known default administrator record.
          python3 - <<'PY'
from pathlib import Path
import os
import re

source = Path("/tmp/project17-tooling/tooling-db.sql").read_text()

pattern = re.compile(
    r"INSERT\s+INTO\s+`users`\s*\(.*?\)\s*VALUES\s*\(.*?\)\s*;",
    re.IGNORECASE | re.DOTALL
)

source, count = pattern.subn("", source, count=1)

if count != 1:
    raise SystemExit(
        "Expected the seeded users INSERT statement exactly once; "
        f"found {count}. Database import stopped."
    )

Path(os.environ["SCHEMA_SQL"]).write_text(source)
PY

          mysql --defaults-extra-file="$MYSQL_CNF" \
              "$DB_NAME" < "$SCHEMA_SQL"

          USER_ROWS="$(mysql --defaults-extra-file="$MYSQL_CNF" \
              --batch --skip-column-names "$DB_NAME" \
              -e "SELECT COUNT(*) FROM users;")"

          if [[ "$USER_ROWS" != "0" ]]; then
              echo "ERROR: Expected an empty users table after schema import."
              exit 1
          fi

          echo "Tooling database schema imported without the default administrator."
      else
          echo "Tooling users table already exists; schema import skipped."
      fi

      rm -f "$MYSQL_CNF" "$SCHEMA_SQL"
      trap - EXIT
      unset MYSQL_CNF SCHEMA_SQL

    install -d -m 0755 /var/www/html

    # Deploy only the application's HTML directory.
    cp -a --no-preserve=ownership /tmp/project17-tooling/html/. /var/www/html/

    # Replace the old Project 15 hard-coded database connection.
    python3 - <<'PY'
from pathlib import Path
import re

file_path = Path("/var/www/html/functions.php")
source = file_path.read_text()

pattern = re.compile(
    r"(\$[A-Za-z_][A-Za-z0-9_]*\s*=\s*mysqli_connect\s*\().*?(\)\s*;)",
    re.S
)

replacement = (
    r"\g<1>"
    "getenv('PROJECT17_DB_HOST'), "
    "getenv('PROJECT17_DB_USER'), "
    "getenv('PROJECT17_DB_PASSWORD'), "
    "getenv('PROJECT17_DB_NAME')"
    r"\g<2>"
)

source, count = pattern.subn(replacement, source, count=1)

if count != 1:
    raise SystemExit(
        "Expected one mysqli_connect assignment in functions.php; "
        f"found {count}. Application configuration was not changed."
    )

file_path.write_text(source)
print("Project 17 database connection configuration updated.")
PY

    # Harden Tooling application authentication and administrator access.
    python3 - <<'PY_AUTH'
from pathlib import Path

app = Path("/var/www/html")

functions_php = r"""<?php
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

$db_host = getenv('PROJECT17_DB_HOST');
$db_user = getenv('PROJECT17_DB_USER');
$db_password = getenv('PROJECT17_DB_PASSWORD');
$db_name = getenv('PROJECT17_DB_NAME');

$db = mysqli_connect($db_host, $db_user, $db_password, $db_name, 3306);

if (!$db) {
    error_log("Project 17 Tooling database connection failed.");
    http_response_code(500);
    exit("Application database connection is unavailable.");
}

mysqli_set_charset($db, 'utf8mb4');

$username = "";
$email = "";
$errors = array();

if (isset($_POST['register_btn'])) {
    register();
}

if (isset($_POST['login_btn'])) {
    login();
}

function register()
{
    global $db, $errors, $username, $email;

    $username = trim((string)($_POST['username'] ?? ''));
    $email = trim((string)($_POST['email'] ?? ''));
    $password_1 = (string)($_POST['password_1'] ?? '');
    $password_2 = (string)($_POST['password_2'] ?? '');

    if ($username === '') {
        $errors[] = "Username is required";
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $errors[] = "A valid email address is required";
    }

    if (strlen($password_1) < 12) {
        $errors[] = "Password must contain at least 12 characters";
    }

    if ($password_1 !== $password_2) {
        $errors[] = "The two passwords do not match";
    }

    $admin_creation = isset($_POST['user_type']) && isAdmin();
    $user_type = 'user';
    $status = '0';

    if ($admin_creation) {
        $requested_type = (string)$_POST['user_type'];

        if (!in_array($requested_type, array('admin', 'user'), true)) {
            $errors[] = "Invalid user type";
        } else {
            $user_type = $requested_type;
            $status = '1';
        }
    }

    if (count($errors) !== 0) {
        return;
    }

    $check = mysqli_prepare(
        $db,
        "SELECT id FROM users WHERE username = ? OR email = ? LIMIT 1"
    );

    if (!$check) {
        error_log("Project 17 Tooling account validation query failed.");
        $errors[] = "Account registration could not be completed";
        return;
    }

    mysqli_stmt_bind_param($check, "ss", $username, $email);
    mysqli_stmt_execute($check);
    $existing = mysqli_stmt_get_result($check);
    $already_exists = mysqli_num_rows($existing) > 0;
    mysqli_stmt_close($check);

    if ($already_exists) {
        $errors[] = "That username or email address is already registered";
        return;
    }

    $password_hash = password_hash($password_1, PASSWORD_DEFAULT);

    if ($password_hash === false) {
        $errors[] = "Password processing failed";
        return;
    }

    $stmt = mysqli_prepare(
        $db,
        "INSERT INTO users (username, email, user_type, password, status)
         VALUES (?, ?, ?, ?, ?)"
    );

    if (!$stmt) {
        error_log("Project 17 Tooling account insertion could not be prepared.");
        $errors[] = "Account registration could not be completed";
        return;
    }

    mysqli_stmt_bind_param(
        $stmt,
        "sssss",
        $username,
        $email,
        $user_type,
        $password_hash,
        $status
    );

    if (!mysqli_stmt_execute($stmt)) {
        error_log("Project 17 Tooling account insertion failed.");
        mysqli_stmt_close($stmt);
        $errors[] = "Account registration could not be completed";
        return;
    }

    $new_user_id = mysqli_insert_id($db);
    mysqli_stmt_close($stmt);

    if ($admin_creation) {
        $_SESSION['success'] = "New user successfully created";
        header('Location: admin_tooling.php');
        exit;
    }

    session_regenerate_id(true);
    $_SESSION['user'] = getUserById($new_user_id);
    $_SESSION['success'] = "You are now logged in";
    header('Location: index.php');
    exit;
}

function getUserById($id)
{
    global $db;

    $stmt = mysqli_prepare($db, "SELECT * FROM users WHERE id = ? LIMIT 1");

    if (!$stmt) {
        return null;
    }

    mysqli_stmt_bind_param($stmt, "i", $id);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);
    $user = mysqli_fetch_assoc($result);
    mysqli_stmt_close($stmt);

    return $user;
}

function e($value)
{
    return htmlspecialchars(
        trim((string)$value),
        ENT_QUOTES | ENT_SUBSTITUTE,
        'UTF-8'
    );
}

function display_error()
{
    global $errors;

    if (count($errors) > 0) {
        echo '<div class="error">';

        foreach ($errors as $error) {
            echo e($error) . '<br>';
        }

        echo '</div>';
    }
}

function isLoggedIn()
{
    return isset($_SESSION['user']);
}

if (isset($_GET['logout'])) {
    $_SESSION = array();

    if (ini_get('session.use_cookies')) {
        $params = session_get_cookie_params();

        setcookie(
            session_name(),
            '',
            time() - 42000,
            $params['path'],
            $params['domain'],
            $params['secure'],
            $params['httponly']
        );
    }

    session_destroy();
    header('Location: login.php');
    exit;
}

function login()
{
    global $db, $username, $errors;

    $username = trim((string)($_POST['username'] ?? ''));
    $password = (string)($_POST['password'] ?? '');

    if ($username === '') {
        $errors[] = "Username is required";
    }

    if ($password === '') {
        $errors[] = "Password is required";
    }

    if (count($errors) !== 0) {
        return;
    }

    $stmt = mysqli_prepare(
        $db,
        "SELECT * FROM users WHERE username = ? LIMIT 1"
    );

    if (!$stmt) {
        error_log("Project 17 Tooling login query could not be prepared.");
        $errors[] = "Login could not be completed";
        return;
    }

    mysqli_stmt_bind_param($stmt, "s", $username);
    mysqli_stmt_execute($stmt);
    $result = mysqli_stmt_get_result($stmt);
    $user = mysqli_fetch_assoc($result);
    mysqli_stmt_close($stmt);

    if (!$user) {
        $errors[] = "Wrong username/password combination";
        return;
    }

    $stored_hash = (string)$user['password'];
    $authenticated = password_verify($password, $stored_hash);

    // Upgrade an existing legacy MD5 password after successful login.
    if (
        !$authenticated
        && preg_match('/^[a-f0-9]{32}$/i', $stored_hash)
        && hash_equals(strtolower($stored_hash), md5($password))
    ) {
        $authenticated = true;
        $new_hash = password_hash($password, PASSWORD_DEFAULT);

        if ($new_hash !== false) {
            $upgrade = mysqli_prepare(
                $db,
                "UPDATE users SET password = ? WHERE id = ?"
            );

            if ($upgrade) {
                mysqli_stmt_bind_param(
                    $upgrade,
                    "si",
                    $new_hash,
                    $user['id']
                );
                mysqli_stmt_execute($upgrade);
                mysqli_stmt_close($upgrade);
            }
        }
    }

    if (!$authenticated) {
        $errors[] = "Wrong username/password combination";
        return;
    }

    session_regenerate_id(true);
    $_SESSION['user'] = $user;
    $_SESSION['success'] = "You are now logged in";

    if ($user['user_type'] === 'admin') {
        header('Location: admin_tooling.php');
    } else {
        header('Location: index.php');
    }

    exit;
}

function isAdmin()
{
    return isset($_SESSION['user'])
        && isset($_SESSION['user']['user_type'])
        && $_SESSION['user']['user_type'] === 'admin';
}
?>
"""

(app / "functions.php").write_text(functions_php)

def replace_exact(filename, old, new, expected=1):
    path = app / filename
    content = path.read_text()
    count = content.count(old)

    if count != expected:
        raise SystemExit(
            f"STOP: {filename}: expected {expected} occurrence(s), found {count}."
        )

    path.write_text(content.replace(old, new))
    print(f"Updated {filename}: {count} replacement(s).")

replace_exact(
    "login.php",
    'pattern=".{4,16}" placeholder="Password Must Be 4-16 Characters"',
    'autocomplete="current-password"'
)

replace_exact(
    "register.php",
    'pattern=".{8,16}" placeholder=" Password Must Be 8 Characters"',
    'minlength="12" autocomplete="new-password" placeholder="At least 12 characters" required',
    2
)

replace_exact(
    "create_user.php",
    'pattern=".{4,16}" placeholder="Password Must Be 4-16 Characters"',
    'minlength="12" autocomplete="new-password" placeholder="At least 12 characters" required',
    2
)

guard = """if (!isAdmin()) {
    $_SESSION['msg'] = "You must log in first";
    header('location: login.php');
}"""

guard_hardened = """if (!isAdmin()) {
    $_SESSION['msg'] = "You must log in first";
    header('location: login.php');
    exit;
}"""

replace_exact("create_user.php", guard, guard_hardened)
replace_exact("admin_tooling.php", guard, guard_hardened)


replace_exact(
    "register.php",
    'value=" <?php echo $username; ?> "',
    'value="<?php echo e($username); ?>"'
)

replace_exact(
    "register.php",
    'value=" <?php echo $email; ?> "',
    'value="<?php echo e($email); ?>"'
)

replace_exact(
    "create_user.php",
    'value="<?php echo $username; ?>"',
    'value="<?php echo e($username); ?>"'
)

replace_exact(
    "create_user.php",
    'value="<?php echo $email; ?>"',
    'value="<?php echo e($email); ?>"'
)

replace_exact(
    "admin_tooling.php",
    "<?php echo $_SESSION['user']['username']; ?>",
    "<?php echo e($_SESSION['user']['username']); ?>"
)

print("Project 17 Tooling authentication hardening applied.")
PY_AUTH

    # Create the health-check endpoint used by the internal ALB.
    printf 'healthy\n' > /var/www/html/healthstatus

    # Set readable permissions on the shared application files.
    find /var/www/html -type d -exec chmod 755 {} +
    find /var/www/html -type f -exec chmod 644 {} +

fi

# Provide database settings to PHP through a protected Apache configuration.
python3 - <<'PY'
from pathlib import Path
import os

def apache_quote(value):
    return '"' + value.replace('\\', '\\\\').replace('"', '\\"') + '"'

settings = {
    "PROJECT17_DB_HOST": os.environ["DB_HOST"],
    "PROJECT17_DB_NAME": os.environ["DB_NAME"],
    "PROJECT17_DB_USER": os.environ["DB_USER"],
    "PROJECT17_DB_PASSWORD": os.environ["DB_PASSWORD"],
}

config_lines = [
    f"SetEnv {name} {apache_quote(value)}"
    for name, value in settings.items()
]

config_path = Path("/etc/apache2/conf-available/project17-tooling-db.conf")
config_path.write_text("\n".join(config_lines) + "\n")
config_path.chmod(0o600)
PY

# Generate a self-signed certificate for internal HTTPS.
install -d -m 0755 /etc/apache2/ssl

openssl req -x509 -nodes -days 365 \
    -newkey rsa:2048 \
    -keyout /etc/apache2/ssl/project17-tooling.key \
    -out /etc/apache2/ssl/project17-tooling.crt \
    -subj "/CN=tooling.samueldomain.dpdns.org"

chmod 600 /etc/apache2/ssl/project17-tooling.key
chmod 644 /etc/apache2/ssl/project17-tooling.crt

# Configure Apache HTTPS virtual host.
cat > /etc/apache2/sites-available/project17-tooling.conf <<'APACHE'
<VirtualHost *:443>
    ServerName tooling.samueldomain.dpdns.org
    DocumentRoot /var/www/html

    SSLEngine on
    SSLCertificateFile /etc/apache2/ssl/project17-tooling.crt
    SSLCertificateKeyFile /etc/apache2/ssl/project17-tooling.key

    <Directory /var/www/html>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    Alias /healthstatus /var/www/html/healthstatus

    ErrorLog $${APACHE_LOG_DIR}/project17-tooling-error.log
    CustomLog $${APACHE_LOG_DIR}/project17-tooling-access.log combined
</VirtualHost>
APACHE

a2enmod ssl rewrite headers env
a2enconf project17-tooling-db
a2dissite 000-default
a2ensite project17-tooling

# Verify Apache configuration before starting the service.
apache2ctl configtest

systemctl enable apache2
systemctl restart apache2

# Mark deployment complete only after application and Apache setup succeed.
touch /var/www/.project17-tooling-ready

# Release the shared EFS deployment lock after successful configuration.
flock -u 9

echo "Project 17 Tooling application configuration completed successfully."
