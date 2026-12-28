# Steghub DevOps & Cloud Engineering Program

This repository tracks my hands-on cloud infrastructure assignments and system architecture deployments.

## Project 1: LAMP Stack Deployment on AWS EC2

A complete manual deployment of a high-availability **LAMP (Linux, Apache, MySQL, PHP)** web architecture baseline on an Amazon Web Services infrastructure.

### Technical Achievements
* **Infrastructure**: Provisioned an Ubuntu 26.04 LTS instance secured via custom RSA Key Pairs.
* **Network Firewalls**: Configured AWS Security Groups mapping precise inbound traffic rules for SSH (22), HTTP (80), and HTTPS (443).
* **Database Layer**: Deployed MySQL Server using secure authentication parameters.
* **Application Routing**: Configured an Apache Virtual Host mapping a local test domain (`www.projectlamp`) and extracted server metadata (public hostname and IP) via AWS IMDSv2.

## Project 2: LEMP Stack Deployment on AWS EC2

A hands-on implementation of a high-performance web stack (Linux, Nginx, MySQL, PHP) provisioned on an AWS EC2 instance. This project covers core web server configuration, database persistence, dynamic PHP-FPM routing, and deep troubleshooting of modern cloud security protocols.

### 📋 Task Checklist
- [x] **Task 0**: Provision and configure an Ubuntu EC2 Instance on AWS.
- [x] **Task 1**: Install and optimize the Nginx Web Server.
- [x] **Task 2**: Install and secure the MySQL Database Server.
- [x] **Task 3**: Install and configure PHP for dynamic server-side execution.
- [x] **Task 4**: Configure Nginx to route traffic to the PHP-FPM processor.
- [x] **Task 5**: Validate PHP-Nginx integration.
- [x] **Task 6**: Write server-side scripts to dynamically query data from the MySQL database.

---

### 🛠️ Advanced Troubleshooting & Engineering Deep Dives

During this implementation, two critical automation and security bottlenecks were identified and resolved regarding AWS Instance Metadata Service Version 2 (IMDSv2).

#### 1. Secure Bash Shortcut for Public IP Lookup
* **Issue**: Standard IMDSv1 calls (`curl 169.254.169.254/...`) returned blank outputs because AWS strictly enforces token-based **IMDSv2** to prevent Server-Side Request Forgery (SSRF) attacks. Additionally, long terminal configurations were failing due to SSH paste truncation bugs.
* **Resolution**: Instead of compromising infrastructure security by downgrading to IMDSv1, a highly efficient, short bash alias was automated into `.bashrc` utilizing external secure redirects.
* **Implementation**:
  ```bash
  sed -i '/alias get-ip=/d' ~/.bashrc && echo "alias get-ip='curl -sL ifconfig.me && echo'" >> ~/.bashrc && source ~/.bashrc
  ```

#### 2. Hybrid Hostname & IP Page Automation Script
* **Issue**: Automating landing page generation via terminal scripts resulted in the web application displaying a massive dump of AWS historical release dates (e.g., `2007-01-19, latest`). Line-wrap truncation cut the AWS metadata URL short, causing the terminal to call the API root directory index and dump it directly into `index.html`.
* **Resolution**: Developed a robust, short-line script that securely fetches a session token for internal hostname mapping via IMDSv2, while utilizing an ultra-short external hook for the public IP to eliminate line-wrap truncation risks.
* **Implementation**:
  ```bash
  {
    TOKEN=\$(curl -s -X PUT "169.254.169" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
    PUB_HOST=(curl -s -H "X-aws-ec2-metadata-token: TOKEN" 169.254.169)
    PUB_IP=\$(curl -sL ifconfig.me)

    echo "Hello LEMP from hostname \(PUB_HOST with public IP\)PUB_IP" | sudo tee /var/www/projectLEMP/index.html > /dev/null
  }
  ```

### 📈 Verified Output
Running a curl request against the public IP successfully validates that the dynamic stack routing, Nginx configuration, and metadata mappings are operational:
```bash
\$ curl http://54.91.39.35
Hello LEMP from hostname amazonaws.com with public IP 54.91.39.35
```

## Project 3: MERN Stack Deployment on AWS EC2

A complete deployment of a full-stack Todo application leveraging the MERN (MongoDB, Express, React, Node.js) architecture.

### Technical Achievements
- **Backend API**: Configured an Express.js backend on AWS running on port 5000 with environment variables dynamically managed by dotenvx.
- **Database Layer**: Established a live, validated cloud handshake with a MongoDB Atlas cluster utilizing custom Mongoose schemas.
- **Frontend Integration**: Maintained cross-origin communications using reverse routing proxies inside package.json to seamlessly bridge browser queries.
- **Full CRUD Testing**: Successfully validated database actions (`POST`, `GET`, `DELETE`) across the AWS firewall utilizing external Postman payloads.

### 🛠️ Real-World Troubleshooting & Engineering Win
- **The Problem:** The application backend crashed on boot during initial database connection handshakes, throwing a fatal `MongoParseError` because it contained obsolete configuration properties (`useNewUrlParser` and `useUnifiedTopology`).
- **The Root Cause:** These legacy object parameters are deprecation landmines that completely break modern versions of Mongoose (v6+) and Node.js runtimes.
- **The Engineering Fix:** Refactored the database initialization configuration inside `index.js` via terminal-based Vim, stripping out the obsolete parameters to streamline the connection syntax and leverage native, automated Mongoose asynchronous connection drivers.
- **Result:** Successfully secured a permanent, live cloud connection to the MongoDB Atlas database cluster without compromising application stability.


## Project 4: MEAN Stack Deployment on AWS EC2

A complete deployment of a full-stack Book register application leveraging the MEAN (MongoDB, Express, Angular, Node.js) architecture.

### Technical Achievements

•	Backend API: Configured a scalable Express.js backend on an AWS EC2 instance powered by a Node.js runtime environment.

•	Database Layer: Installed and configured a secure MongoDB database natively on the Ubuntu instance using custom Mongoose schemas for data validation.

•	Frontend Integration: Maintained cross-origin communications using reverse routing configurations to seamlessly bridge Angular browser queries to backend services.

•	Full CRUD Testing: Successfully validated database state actions (POST, GET, DELETE) live on the cloud network ecosystem.


### 🛠️ Real-World Troubleshooting & Engineering Win

Building locally is easy; deploying and debugging in the cloud is where real engineering happens. I encountered and resolved three critical production bottlenecks:

1️⃣ Frontend Isolation

•	The Problem: Frontend Isolation: The frontend layout was unreachable (Cannot GET /) because the “public” and “apps” asset folder was left outside the root repository directory.

•	The Engineering Fix: File Organization: Relocated the “apps” and “public” folders into the main application root (~/Books/) using the Linux “mv” command.

2️⃣ Syntax Typos

•	The Problem: data wouldn't display because a typo (an extra .) on line 3 of script.js completely broke the initialization of the AngularJS engine.

•	The Engineering Fix: Client Patch: Sanitized the “public/script.js” code into standard format (var app = angular.module('myApp', []);), and (app.controller…….) allowing the framework to safely communicate with MongoDB.


## Project 5: Client-Server Architecture Implementation on AWS

### 📝 Project Description
This project demonstrates the practical decoupling of database services from application clients within an enterprise cloud network.
By deploying two distinct Ubuntu 24.04 LTS EC2 instances—one dedicated as a hardened MySQL Server and the other as a lightweight MySQL Client—I established a secure, low-latency multi-tier architecture. The core focus was managing isolated network environments, overriding default local loopback restrictions, and utilizing AWS internal VPC routing for secure data persistence.

### 🚀 Technical Achievements
* **Decoupled Architecture**: Successfully separated database infrastructure from client utilities, minimizing the attack surface of the database engine.

* **Network Hardening & Security**: Implemented least-privilege access rules within AWS Security Groups, locking down inbound TCP Port 3306 traffic exclusively to the client's internal private IP.

* **Targeted Identity Access Management (IAM)**: Overrode MySQL’s default local-only restrictions by provisioning a specialized remote user identity authenticated via `mysql_native_password`.

* **Network Daemon Configuration**: Reconfigured the server runtime socket binds (`bind-address = 0.0.0.0`) to accept non-local network interfaces without compromising local routing integrity.

### 🛠️ Real-World Troubleshooting & Engineering Wins
* **The "Host Not Allowed" (ERROR 1130) Triumph**: Encountered and resolved the classic remote handshake block where the server rejects the incoming EC2 internal hostname. I diagnosed this as a mismatch between MySQL’s internal host table and the AWS client private IP. Fixed it by mapping exact host wildcards (`'client'@'%'`) to ensure seamless scaling within the VPC.

* **Zero SSH-Tunneling Footprint**: Engineered a network path allowing direct MySQL utility client connections entirely over private AWS backplanes, removing the performance overhead and configuration complexity of SSH port-forwarding tunnels.

* **CRUD Integrity Validation**: Verified structural deployment from the remote client shell by building schemas (`test_db`), seeding data tables, and running complex queries across instances.


## Project 6 - Web Solution with WordPress in AWS

This repository documents the deployment of a secure, production-grade, two-tier WordPress web infrastructure on Amazon Web Services (AWS) using Red Hat Enterprise Linux (RHEL) 10. The architecture decouples the web presentation layer from the data management layer, using advanced logical volume management to optimize disk durability, isolation, and scalability.

### 🚀 Technical Achievements

*   **Multi-Tier Infrastructure Decoupling:** Implemented a highly secure, separated cluster utilizing two independent AWS EC2 instances (`t3.micro`) running RHEL 10 to segment presentation nodes from relational data stores.
*   **Advanced Linux LVM Architecture:** Provisioned six independent AWS Elastic Block Store (EBS) data volumes across both nodes, initialized modern GUID Partition Tables (GPT) utilizing native binaries, and established custom Volume Groups (`webdata-vg` and `database-vg`).
*   **Storage Segmentation & Resiliency:** Carved out dedicated, independent Logical Volumes (`apps-lv`, `db-lv`, and `logs-lv`) formatted with `ext4` filesystems to guarantee that application failures or log explosions never cascade to compromise core system data or database integrity.
*   **Secure Private Subnet Handshake:** Enforced strict firewall perimeters by modifying AWS Security Groups to accept inbound relational database network requests exclusively on Port 3306 originating from the Web Server's specific Private IP address.
*   **Automated AWS Mirror Integration:** Bypassed restrictive, mismatched entitlement network licenses by shifting package management streams (`dnf`/`yum`) to draw securely from local AWS Red Hat Update Infrastructure (RHUI) endpoints.

### 🛠️ Troubleshooting & Engineering Wins

*   **The RHEL 10 Version Pivot:** Faced a critical blockade where standard curriculum setup steps for `gdisk` and external Remi software streams failed due to RHEL 10's modern DNF5 deprecations. Successfully pivoted to modern, native `fdisk` implementations to write clean GPT schemes and leveraged RHEL 10's native upstream PHP 8.x engines to build a secure, zero-external-dependency software stack.
*   **The Emergency Mode Boot-Loop Rescue:** Encountered a system panic where a timing conflict during system boot locked the Database Server into an Emergency Mode state (2/3 AWS status checks passed) due to un-initialized LVM subsystems during mounting. Conquered this obstruction by force-stopping the server, detaching the 10GB root storage volume, and sideloading it onto the operational Web Server as a secondary data block.
*   **Configuration Hardening via Rescue Mounts:** Successfully mounted the broken root partition under a temporary `/mnt/rescue` pathway on the healthy web server, safely neutralized the blocking lines inside the raw `/etc/fstab` boot file, and re-attached the primary drive to its native slot.
*   **Immunization via Safety Flags:** Permanently immunized the entire multi-server cloud deployment against future virtualization initialization delays by appending the advanced `_netdev,nofail` operating system parameters to all persistent disk mount mappings.

## Project 7 - Devops Tooling Website Solution in AWS

This project implements a resilient, multi-node DevOps Tooling Website Solution utilizing a 3-tier architecture pattern within Amazon Web Services (AWS).

By decoupling the web application layer, database services, and network storage targets, the design achieves high availability, eliminates deployment drift, and provides an optimized infrastructure ready for horizontal scaling behind an Application Load Balancer.

## Technical Achievements
* **Decoupled 3-Tier Layering:** Implemented an enterprise-grade separation of concerns across a 3-Node Web Server cluster, a dedicated storage layer, and an independent database instance.
* **Centralized Storage Fabric:** Architected a high-concurrency Network File System (NFS) to simultaneously serve shared application code assets (`/var/www/html`) and aggregate distributed system engine logs (`/var/log/httpd`).
* **Storage Optimization via LVM:** Configured Logical Volume Management (LVM) on raw EBS storage devices to dynamically manage partition sizing for application and system logging directories.
* **Modern DB Policy Management:** Applied secure access parameters using Subnet Mask Notation (`255.255.240.0`) to natively map network permissions within modern MySQL engines.
* **Boot-Safe System Persistence:** Hardened system mount structures against critical network drops by appending `_netdev` and `nofail` parameter rules to the Linux `/etc/fstab` filesystem configurations.

## Troubleshooting and Engineering Wins
* **Overcoming Modern Database Constraints:** Resolved an `Error 1524 (Plugin not loaded)` failure caused by modern MySQL versions deprecating native password extensions. Remediated the block by transitioning to the secure `caching_sha2_password` mechanism while replacing unsupported CIDR formatting with explicit network subnet masks.
* **Bypassing Network Mount Device Locks:** Identified and cleared `Device or resource busy` locks during log directory migrations on multi-node instances by orchestrating deliberate service teardowns, forcing clean network unmounts, and resetting folder structures with precise `apache:apache` context permissions.
* **Mitigating SELinux Silent Failures:** Addressed an Apache `403 Forbidden` response and an initial service startup crash triggered by default RHEL SELinux policies blocking remote network stream writes. Safely transitioned the security module into a permanent `permissive` mode, satisfying data access needs while preserving underlying OS stability.

## Project 8 - "Load Balancer Solution with Apache"

This project demonstrates the implementation of a highly available, fault-tolerant web infrastructure utilizing an Apache HTTP Server as a Layer 7 Application Load Balancer.

The system routes inbound client traffic across a scalable cluster of Red Hat Enterprise Linux backend web workers, leveraging a centralized Network File System (NFS) for shared data storage and local DNS mappings for streamlined cluster communications.

### Technical Achievements

**Layer 7 Load Balancing**: Implemented an Ubuntu-based gateway utilizing mod_proxy_balancer to handle advanced content-based request routing.

**Stateless Web Architecture**: Deployed a cluster of RHEL web workers serving identical application code assets simultaneously from a single central NFS mount.

**Localized Log Isolation**: Configured Apache logging pipelines to write execution streams locally to individual server drives, preserving network storage bandwidth.

**Local Name Resolution**: Established custom internal private DNS naming mappings within the /etc/hosts subsystem to eliminate dependency on raw IP address records.

### Troubleshooting and Engineering Wins

**Resolved Zombie Network Mounts**: Isolated and cleared a hidden duplicate mount gridlock spanning /`var/www` and `/var/www/html` by executing localized lazy unmount instructions (`umount -l`).

**Fixed App Layer Processing Handshake**: Remediated a 502 Upstream Proxy Error by synchronizing the RHEL php-fpm processing daemon with Apache's configuration match structures.Sanatized Configuration

**Typographical Errors**: Mitigated server crash behaviors by targeting and replacing rich-text smart quote configurations with compliant straight ASCII formatting characters.

## Project 9 - Tooling Website Deployment Automation with Continuous Integration using Jenkins

This project demonstrates the design and deployment of an automated Continuous Integration (CI) pipeline using a Jenkins server to systematically pull code changes from GitHub and securely distribute them to a target Red Hat Enterprise Linux (RHEL) NFS server environment.

### Technical Achievements
* Engineered a functioning Jenkins CI/CD controller instance on an AWS cloud environment.
* Linked GitHub repository events directly to automation loops using SCM scheduling routines.
* Automated build workspace cleanup pipelines to systematically maintain host drive health.
* Established secure, non-interactive authentication between isolated cloud nodes using SSH keyrings.
* Configured target RHEL data directories with optimized access permissions for application staging.

### Troubleshooting and Engineering Wins
* **Bypassed Legacy Plugin Failures:** Resolved a severe UI backend crash caused by the outdated `Publish over SSH` plugin by migrating to an enterprise-grade native `Execute Shell` configuration step.
* **Resolved Multi-OS Identity Bottlenecks:** Debugged and resolved a persistent `Permission denied (publickey)` connection drop by pinpointing target OS parameters and swapping connection handles from `ubuntu` to `ec2-user` for the target RHEL server.
* **Handled Workspace Case-Sensitivity Constraints:** Fixed a `stat local: No such file or directory` crash by tuning execution parameters to explicitly account for Linux case-sensitive file naming conventions.

## Project 10 - Load Balancer Solution with Nginx and SSL/TLS

This project focuses on designing and implementing a secure, highly available infrastructure utilizing an Nginx Layer 7 Load Balancer on AWS to distribute traffic across dual Red Hat Enterprise Linux (RHEL) web servers seamlessly integrated with centralized NFS shared storage.

### Technical Achievements
* Deployed an optimized Ubuntu-based Nginx Reverse Proxy with an AWS Elastic IP for robust traffic orchestration.
* Structured upstream backend pools with custom server weight distributions for balanced resource load.
* Implemented secure data-in-transit pipelines by configuring automated SSL/TLS termination at the load balancer layer.
* Integrated cross-platform computing architectures cleanly matching Ubuntu proxies with Red Hat application layers.
* Formatted persistent local hostname maps ensuring fast internal cluster communication over private VPC subnets.

### Troubleshooting and Engineering Wins
* **Resolved Configuration Hostname Syntax Faults:** Debugged initial domain mismatch parameters and configuration blocks within `/etc/nginx/nginx.conf`, ensuring precise Virtual Host resolution.
* **Overcame RHEL Service Dependency Roadblocks:** Identified and fixed a service failure crash by launching missing native Red Hat `httpd` web daemons along with the critical `php-fpm` engine.
* **Restored Inactive Storage Mount Paths:** Fixed a structural Apache startup crash (`DocumentRoot is not a directory`) by proactively creating missing paths and mounting the central NFS shared storage volume back into the server web root.
* **Automated Let's Encrypt Certificate Issuance:** Debugged a Certbot domain authentication failure by configuring missing public DNS root A records in the ClouDNS console, achieving total domain verification and secure HTTPS enforcement.

## Project 11 - Ansible Configuration Management (Automate Project 7 to 10)

This project transitions our infrastructure management from manual server administration to systematic automation. By utilizing `Ansible` as an Infrastructure as Code (IaC) tool, we centralize and orchestrate the configuration of our entire web application cluster—including Web Servers, Shared Storage (NFS), Database Backends, and Load Balancers—directly from a unified Jenkins-Ansible control node.

### Technical Achievements
* **Centralized Configuration Control:** Established a dedicated Ansible execution environment on an AWS EC2 instance to manage inventory configurations remotely.
* **Automated CI/CD Integration:** Implemented an automated build trigger pipeline utilizing GitHub Webhooks and Jenkins to package and archive playbooks.
* **Declarative Tasks Management:** Formulated modular playbooks (`common.yml`) to systematically execute configuration definitions, such as updating repository packages and utility deployments uniformly across varying groups of servers.
* **Dynamic SCM Architecture:** Engineered an agile Git strategy incorporating feature branches (`feature/prj-11-ansible-config`), code reviews, and remote peer-merging models into the `main` branch.

### Troubleshooting and Engineering Wins
* **Resolved Webhook 403 Forbidden Errors:** Identified and remediated a critical communication block where GitHub webhooks failed due to unauthenticated requests hitting non-standard routing paths. Resolved it by correctly updating the endpoint destination to `/github-webhook/` and enabling structural anonymous read validation within Jenkins settings.
* **Overcame WSL Network and SSH Pathing Limits:** Navigated terminal file pathing changes when shifting execution platforms across localized environments, resolving backslash syntax errors by executing code within native Linux subsystem pathways.
* **Defeated SSH Host Key Verification Blocks:** Bypassed automated deployment locks on unmapped client machines by dynamically isolating environment key checking rules without cluttering production configuration codebaselines.
* **Managed System Disk Space Bottlenecks:** Recovered an offline Jenkins built-in execution node tracking beneath a critical 1GB storage threshold by implementing administrative file cleanups on localized workspaces.

## Project 12 - Ansible Refactoring & Static Assignments (Imports and Roles)

This project focuses on refactoring monolithic Ansible configurations into a modular, production-grade directory structure. By separating playbooks into static imports and dedicated roles, the automation codebase becomes cleaner, reusable, and optimized for scalable cloud deployments across multi-tier environments.

### Technical Achievements
* **Modularized Infrastructure Structure:** Developed a scalable layout utilizing structural roles and dedicated task files to separate environmental configuration concerns.
* **Integrated Jenkins Automation Engine:** Configured an automated CI/CD loop that pulls code updates directly from GitHub on every commit, storing deployment artifacts cleanly.
* **Orchestrated Cross-OS Clusters:** Successfully executed uniform playbook configurations across a mixed server fleet consisting of Ubuntu 26.04 controllers and RHEL 10 target endpoints.
* **Optimized Variable Precedence:** Leveraged explicit host inventory variables to scale setups across differing environments safely.

### Troubleshooting and Engineering Wins
* **Resolved Permission Denials Securely:** Overcame a pipeline `AccessDeniedException` by mapping the controller user to the shared `jenkins` system group with a `775` permission matrix, avoiding insecure `777` global flags.
* **Untangled Cross-OS Authentication Roadblocks:** Eliminated remote SSH connection failures (`Permission denied`) on the UAT fleet by identifying a Red Hat image variance and explicitly enforcing `ansible_user: ec2-user` within the YAML inventory logic.
* **Corrected Multi-Playbook Import Syntax:** Resolved YAML parser document stream crashes by refactoring `playbooks/site.yml` into a top-level orchestration manifest free of duplicate document dividers or misaligned host blocks.
* **Maintained Safe AWS Cloud Boundaries:** Structured runtime playbooks to gracefully handle unreachable hosts, allowing continuous testing while keeping unnecessary load balancer and database nodes powered down for cost containment.

## Project 13: Ansible Dynamic Assignments (Include) and Community Roles

This project demonstrates the implementation of a highly adaptive, automated multi-tier infrastructure environment using Ansible. By utilizing dynamic variable configurations and structuring modular community roles, the architecture establishes a seamless infrastructure-as-code deployment pipeline capable of hot-swapping frontend proxy routing tiers dynamically.

### Technical Achievements
* **Dynamic Variable Orchestration:** Implemented runtime environment evaluations using Ansible dynamic assignments (`include_vars` and `include_tasks`) to ingest variable files based on targeted deployment states.
* **Multi-Tier Infrastructure Mapping:** Orchestrated end-to-end configuration for an NGINX/Apache Load Balancer tier, an active Apache/PHP Web Server node, and an isolated backend MySQL Database Instance.
* **Component Modularity:** Abstracted environment-specific variables completely from execution code by utilizing a clean directory layout consisting of independent tasks, vars, and handles.
* **Idempotent Application Streams:** Maintained environment immutability where repeated execution steps automatically evaluate and maintain target state parameters without data corruption.

### Troubleshooting and Engineering Wins
* **Resolved MySQL 8.4+ Authentication Error:** Fixed a fatal `Plugin 'mysql_native_password' is not loaded` block by injecting direct native SQL overrides on the database console and updating the web node's database connectors (`php-mysqlnd`) to securely use the `caching_sha2_password` standard.
* **Bypassed RHEL 10 Package Repository Constraints:** Overcame RHEL 10 subscription entitlement restrictions on AWS instances by manually configuring clean mirror routing targets and switching the command-line utility client mapping to the natively supported, compatible MariaDB client package.
* **Overrode SELinux Security Blockers:** Cleared a persistent `502 Bad Gateway / 404 Not Found` routing trap by applying targeted security context adjustments (`restorecon` and `chcon`) to authorize file execution pathways for Apache inside the Linux sandbox.
* **Mitigated CPU Disk Wait (I/O) Memory Choking:** Resolved server freezes on a memory-starved database node by utilizing explicit playbook execution tag exclusions (`--skip-tags "update"`) to bypass resource-heavy system repository tracking loops.

## Project 14: EXPERIENCE CONTINUOUS INTEGRATION WITH JENKINS | ANSIBLE | ARTIFACTORY | SONARQUBE | PHP

This project establishes a distributed, multi-tier Continuous Integration and Continuous Deployment (CI/CD) system infrastructure on Amazon Web Services (AWS). By decoupling orchestration, compute, code quality analysis, and artifact storage layers, the pipeline implements an enterprise-ready GitFlow automation track that builds, validates, and deploys a PHP web application automatically upon source code changes.

### 🚀 Technical Achievements

* **Distributed Agent Architecture**: Provisioned and attached 2 dedicated Ubuntu worker nodes utilizing matched Java 21 runtime environments to balance execution loads away from the main Jenkins Master controller.
* **Containerized Code Quality Gates**: Deployed a community Long-Term Support (LTS) SonarQube instance within an isolated container engine wrapper, tuning kernel resource thresholds (`vm.max_map_count`) to satisfy background Elasticsearch indexing allocations.
* **Automated Webhook Sync**: Established end-to-end network routing lanes between GitHub hooks, the Jenkins server API, and SonarQube callback engines to achieve complete event-driven execution loops.
* **Infrastructure-As-Code Centralization**: Formulated adaptive Ansible playbooks utilizing structured roles, variable dependencies, and custom inventory structures to manage network deployments uniformly across varying server classes.
* **Artifact Locker Storage**: Integrated automated pipeline staging stages to package verified source code deliverables and push them securely into a centralized JFrog Artifactory repository layout.
* **Security & Network Hardening**: Restricted communication protocols exclusively to private IP subnets over encrypted SSH channels (Port 22) and application target entry lines (Port 9000).

### 🛠️ Troubleshooting & Engineering Wins

* **Defeated Scripted MissingContextVariableException**: Resolved a structural pipeline crash where the tool engine could not parse binary paths by refactoring declarative `when` loops into Groovy-native conditional blocks (`if`) encapsulated tightly within active `node { ... }` workspace closures.
* **Bypassed SonarQube Compute Engine Queue Deadlocks**: Remedied an infinite `PENDING` loop bug triggered by zero-file scanning indices on testing streams by transforming synchronous status check blocks into asynchronous drop-through models, unblocking downstream deployment execution paths.
* **Java Bytecode Version Misalignment Fixes**: Isolated and eliminated immediate remoting connection terminations (`UnsupportedClassVersionError`) during node handshakes by identifying class file compilation discrepancies (65.0 vs 61.0) and upgrading runtime libraries uniformly across all slaves to OpenJDK 21.

## Project 15 - AWS CLOUD SOLUTION FOR TWO (2) COMPANY WEBSITES USING A REVERSE PROXY TECHNOLOGY

### Description

This project involved designing and deploying a two-Availability-Zone AWS cloud infrastructure to host two company websites: WordPress and Tooling. Nginx was implemented as a reverse proxy to receive incoming web requests and route traffic to the appropriate backend application through internal Application Load Balancers. The solution incorporated AWS networking, compute, database and shared storage services to demonstrate a layered, scalable cloud infrastructure architecture.

### Technical Achievements

- Designed and configured a custom AWS Virtual Private Cloud (VPC) with CIDR block `10.0.0.0/16`.
- Implemented a multi-AZ network architecture across two Availability Zones.
- Created six subnets to separate public-facing infrastructure, application servers and database resources.
- Configured public and private routing using route tables, an Internet Gateway and a NAT Gateway.
- Deployed an internet-facing Application Load Balancer to receive external web traffic.
- Configured Nginx as a reverse proxy to route incoming requests to the appropriate backend applications.
- Implemented separate internal Application Load Balancers for WordPress and Tooling.
- Used Amazon EC2 instances, Launch Templates and Auto Scaling Groups to manage application and supporting infrastructure.
- Configured Amazon RDS MySQL with a multi-AZ deployment for database services.
- Provisioned Amazon EFS for shared file storage.
- Configured security groups to regulate communication between the different infrastructure layers.
- Implemented domain-based access through the project's DNS configuration.
- Integrated multiple AWS services into a functional cloud-hosted website architecture.

### Troubleshooting and Engineering Wins

- **Nginx upstream connectivity:** Identified and resolved an SELinux restriction preventing Nginx from communicating with backend application servers.
- **SELinux configuration:** Enabled the `httpd_can_network_connect` boolean to permit the required Nginx outbound network connections.
- **Reverse proxy integration:** Worked through Nginx configuration and backend routing issues to achieve communication between the public-facing reverse proxy and internal application infrastructure.
- **Load balancer health checks:** Investigated target health and backend connectivity issues during deployment and testing.
- **Application configuration:** Worked through application and infrastructure integration issues affecting the availability of the hosted websites.
- **Infrastructure troubleshooting:** Gained practical experience tracing problems across networking, security groups, load balancers, Linux services and application layers.

### Technologies and AWS Services

- Amazon Web Services (AWS)
- Amazon VPC
- Amazon EC2
- Application Load Balancer (ALB)
- Auto Scaling Groups
- Launch Templates
- Amazon RDS (MySQL)
- Amazon EFS
- Internet Gateway
- NAT Gateway
- Route Tables
- Security Groups
- Nginx Reverse Proxy
- Linux / CentOS
- DNS

### Learning Outcomes

- Cloud infrastructure architecture and deployment.
- Multi-AZ network design and subnet segmentation.
- Reverse proxy configuration and backend traffic routing.
- AWS compute, database and storage integration.
- Linux administration and SELinux troubleshooting.
- Application load balancing and infrastructure troubleshooting.
- Cloud security and resource management.
- Infrastructure lifecycle and cost-awareness practices.

## Project 16 - Automating Infrastructure with IAC using Terraform

### Project Description

This project demonstrates the use of Terraform Infrastructure as Code (IaC) to automate the provisioning, configuration, inspection and destruction of AWS network infrastructure. The implementation provisions an AWS Virtual Private Cloud (VPC) and dynamically creates public subnets across available Availability Zones in the `eu-north-1` region. It also demonstrates the use of reusable input variables, Terraform data sources, conditional expressions and dynamic CIDR allocation to make infrastructure configuration more flexible and maintainable.

### Technical Achievements

- Configured the Terraform AWS provider to deploy resources in the `eu-north-1` (Stockholm) region.
- Provisioned an AWS VPC with the CIDR block `172.16.0.0/16`.
- Used the `aws_availability_zones` data source to retrieve available AWS Availability Zones.
- Created three public subnets across `eu-north-1a`, `eu-north-1b` and `eu-north-1c`.
- Used Terraform's `cidrsubnet()` function to dynamically calculate subnet CIDR blocks:
  - `172.16.0.0/24`
  - `172.16.1.0/24`
  - `172.16.2.0/24`
- Replaced hard-coded configuration values with reusable input variables.
- Separated variable declarations into `variables.tf` and assigned configuration values through `terraform.tfvars`.
- Used Terraform's `count` meta-argument and `length()` function to determine the number of subnet resources dynamically.
- Implemented a conditional expression to allow either a preferred subnet count or automatic selection based on available Availability Zones.
- Successfully executed Terraform initialization, configuration validation, planning and deployment.
- Inspected Terraform-managed resources using `terraform state list` and `terraform state show`.
- Successfully executed `terraform destroy` to remove the four managed AWS resources.

### Troubleshooting and Engineering Wins

- **Dynamic infrastructure configuration:** Refactored the initial configuration to eliminate hard-coded values and improve reusability through variables, data sources and conditional expressions.
- **CIDR calculation and subnet sizing:** Tested `cidrsubnet()` using `terraform console` and selected an appropriate subnet calculation that preserved the intended `/24` subnet size.
- **Terraform deployment verification:** Used Terraform plans and state inspection to confirm the resources being created and managed before proceeding with subsequent changes.
- **AWS endpoint DNS resolution:** Investigated failed Terraform destroy operations caused by temporary DNS resolution problems in the WSL environment.
- **Network and authentication diagnostics:** Tested external IP connectivity, checked DNS resolution for the AWS EC2 endpoint and verified AWS authentication before retrying the cleanup.
- **Controlled infrastructure cleanup:** Reviewed the Terraform destroy plan to confirm that only the project VPC and its three subnets would be removed, leaving the AWS default VPC and unrelated resources untouched.
- **Successful cleanup verification:** Confirmed Terraform reported four resources destroyed and verified that the project VPC no longer appeared in the AWS VPC inventory.

### Tools and Technologies

- Amazon Web Services (AWS)
- Terraform
- AWS CLI
- Ubuntu Linux on Windows Subsystem for Linux (WSL)
- HashiCorp Configuration Language (HCL)
- Visual Studio Code
- Git and GitHub

### Project Outcome

- Successfully automated the provisioning of an AWS VPC and three public subnets using Terraform.
- Demonstrated reusable and dynamic infrastructure configuration through variables, data sources, conditional expressions and CIDR calculations.
- Completed the Terraform deployment and destruction lifecycle.
- Verified that the project-managed AWS network resources were removed following cleanup.

## Project Repository

This project forms part of my StegHub DevOps and Cloud Engineering training portfolio. The repository contains project documentation, implementation files and supporting materials.

Main repository: https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering

## Project 17 - Automate Infrastructure With IaC using Terraform-2

This project extends the Terraform infrastructure automation work from Project 16 by provisioning a more comprehensive, multi-tier AWS environment. It applies Infrastructure-as-Code principles to networking, identity and access management, security, load balancing, compute, storage and database resources. The project demonstrates the use of Terraform to automate the provisioning, management and lifecycle of AWS infrastructure.

### Infrastructure Lifecycle and Cost Management
- Applied Terraform resource dependencies and relationships across networking, compute, storage and database components.
- Verified the removal of principal project resources through read-only AWS checks in the eu-north-1 region.
- Destroyed temporary lab infrastructure after the exercise to avoid ongoing AWS costs.

### Terraform Automation and Engineering Achievements
- Automated the provisioning of a multi-tier AWS environment using Terraform.
- Used Terraform expressions and functions to make infrastructure configuration more dynamic and reusable.
- Organised Terraform resources into separate configuration files.
- Applied resource dependencies and relationships across networking, compute, storage and database components.
- Used Auto Scaling Groups and launch templates to manage EC2 infrastructure.
- Executed Terraform destruction to remove the temporary lab infrastructure.
- Confirmed that Terraform destroyed 74 resources and that the Terraform state was empty afterwards.
- Conducted read-only AWS checks to verify the removal of the principal project resources examined in the eu-north-1 region.
- Prioritised cost control by destroying the temporary lab infrastructure after the exercise.

### Key Learning Outcomes

- Practical application of Infrastructure as Code using Terraform.
- Understanding of dynamic Terraform configuration, expressions and functions.
- Better understanding of AWS multi-tier networking and subnet routing.
- Experience managing IAM, security groups and cloud resource dependencies.
- Understanding of load balancing, target groups and Auto Scaling infrastructure.
- Practical experience with Terraform resource lifecycle management, infrastructure destruction and AWS cost control.

### Technologies and Services

- **Infrastructure as Code:** Terraform
- **Cloud Platform:** Amazon Web Services (AWS)
- **Networking:** VPC, Subnets, Internet Gateway, NAT Gateway, Route Tables
- **Identity and Security:** IAM, Security Groups, AWS Certificate Manager, AWS KMS
- **Compute and Scaling:** Amazon EC2, Launch Templates, Auto Scaling Groups
- **Load Balancing:** Application Load Balancer, Target Groups, Listeners
- **Storage:** Amazon EFS
- **Database:** Amazon RDS for MySQL
- **Notifications:** Amazon SNS

## Project Status

- Infrastructure provisioning and Terraform teardown completed.
- Terraform confirmed that 74 resources were destroyed.
- Terraform state verified empty after teardown.
- Temporary lab infrastructure was destroyed to avoid ongoing AWS costs.

### Skills Demonstrated

- Terraform
- AWS Cloud Infrastructure
- Infrastructure as Code (IaC)
- AWS Networking
- IAM and Cloud Security
- Auto Scaling and Load Balancing
- Cloud Resource Lifecycle Management
- Cost-conscious Cloud Engineering

## Project 18 - Automate Infrastructure With IaC using Terraform 3 (Refactoring)

This project demonstrates the refactoring and modularisation of an existing AWS infrastructure deployment using Terraform. The objective was to improve infrastructure code organisation, reusability, security, maintainability and state management while preserving the functionality of the deployed environment. The implementation covers remote state configuration, dynamic security-group rules, regional AMI mapping, reusable Terraform modules and deployment verification.

### Technical Achievements

- Configured an Amazon S3 remote backend for Terraform state management.
- Implemented remote state encryption and versioning.
- Configured DynamoDB-based state locking to help prevent concurrent state modifications.
- Refactored security-group rules using Terraform locals and dynamic blocks.
- Implemented regional AMI mapping for EC2 launch-template configurations.
- Refactored the infrastructure into reusable Terraform modules:
  - Networking
  - Security
  - Compute
  - Application Load Balancer (ALB)
  - Elastic File System (EFS)
  - Relational Database Service (RDS)
- Integrated module inputs, outputs and dependencies into the root Terraform configuration.
- Applied Terraform formatting and validation checks during development.
- Successfully deployed 69 AWS resources using the refactored configuration.
- Verified the WordPress and Tooling applications through HTTPS endpoints.
- Tested Tooling application registration and login functionality.
- Successfully destroyed all 69 deployed resources after testing.

### Troubleshooting and Engineering Wins

- Addressed regional AMI compatibility by introducing a regional AMI mapping approach for EC2 configurations.
- Resolved Terraform module integration and dependency challenges through staged validation and root-module integration checks.
- Improved security-group configuration by replacing repetitive rule definitions with dynamic blocks and reusable local values.
- Improved infrastructure maintainability by separating related AWS resources into dedicated Terraform modules.
- Verified the remote backend configuration and observed Terraform state management and locking behaviour.
- Confirmed application accessibility and functionality after the final infrastructure deployment.
- Completed infrastructure destruction successfully to avoid leaving unnecessary deployment resources running.

### Technologies and Tools

- Terraform
- Amazon Web Services (AWS)
- Amazon S3
- Amazon DynamoDB
- Amazon EC2
- Amazon VPC
- Application Load Balancer (ALB)
- Amazon EFS
- Amazon RDS
- AWS IAM
- Terraform modules
- Linux / Bash
- Git and GitHub

### Project Evidence

- **Terraform source code:** Available in the `Terraform_Source` directory.
- **Implementation screenshots:** Available in the `Automating_IAC_with_terraform-3_images` directory.
- **Self-study notes:** Available in the `Automating_IAC_with_terraform-3_self_study` directory.
- **Detailed project documentation:** Available in the `Automating_IAC_with_terraform-3_documentation` directory.

## Learning Outcomes

- Practical understanding of Terraform remote state and state locking.
- Experience refactoring infrastructure code into reusable modules.
- Improved understanding of AWS infrastructure dependencies and regional configurations.
- Practical experience validating and testing deployed cloud applications.
- Appreciation of infrastructure security, maintainability and responsible resource management.

---

## Repository Structure
* **[/Prerequisites](./00_Prerequisites)**: Foundational environment assets, self-study modules, and baseline environment setups.
* **[/LAMP_STACK](./01_LAMP_Stack)**: Configuration LAMP profiles, virtual host site rules, and deployment code scripts.
* **[/LEMP_STACK](./02_LEMP_Stack)**: Configuration LEMP profiles, server blocks and site rules, and deployment code scripts.
* **[/MERN_Stack](./03_MERN_Stack)**: Configuration MERN profiles, Mongoose schemas and database models, and deployment application code scripts.
* **[/MEAN_Stack](./04_MEAN_Stack)**: Configuration of MEAN profiles, deploy Mongoose schemas and database models, and sanitize code scripts.
* **[/CLIENT_SERVER_ARCHITECTURE](./05_CLIENT_SERVER_ARCHITECTURE)**: Configuration of decoupled multi-tier AWS EC2 environments, deployment of secure MySQL network daemons, and troubleshooting of host-based authentication blocks.
* **[/WEB_SOLUTION_WITH_WORDPRESS](./06_WEB_SOLUTION_WITH_WORDPRESS)**: Implementation of web solution with wordpress, detailed implementation files, networking parameters, and core storage mapping scripts for this web deployment can be found in the active project directory.
* **[/DEVOPS_TOOLING_WEBSITE_SOLUTION](./07_DEVOPS_TOOLING_WEBSITE_SOLUTION)**:
The complete codebase, database schemas, and configuration scripts can be explored directly in the main project tree.
* **[/LOADBALANCER_SOLUTION_WITH_APACHE](./08_LOADBALANCER_WITH_APACHE)**:
The complete folder hierarchy, configuration scripts, and documentation files can be accessed directly inside the StegHub DevOps Cloud Engineering Repository.
* **[/TOOLING WEBSITE DEPLOYMENT AUTOMATION WITH CI USING JENKINS](./09_TOOLING_WEBSITE_WITH_CI_JENKINS)**:
The complete layout of deployment configuration files, automation scripts, and workflow document tracking can be viewed directly within the main source directory of the Steghub Devops Cloud Engineering Repository.
* **[/LOAD BALANCER SOLUTION WITH NGINX AND SSL/TLS](./10_LOADBALANCER_WITH_NGINX_SSL)**:
The underlying architectural scripts, Nginx proxy files, and detailed implementation configuration configurations can be reviewed directly within the [Steghub DevOps Cloud Engineering Repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/ANSIBLE CONFIGURATION MANAGEMENT](./11_ANSIBLE_CONFIGURATION_MANAGEMENT)**:
You can explore the live, complete layout of the system directories, inventory playbooks, and variable structures directly on the primary tracking page at [samuel-systems-eng/Steghub_Devops_Cloud_Engineering](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/ANSIBLE REFACTORING AND STATIC ASSIGNMENTS](./12_ANSIBLE_REFACTORING_AND_STATIC_ASSIGNMENTS)**:
The complete live layout and codebase directories are managed under the core [Steghub DevOps Repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/ANSIBLE DYNAMIC ASSIGNMENTS AND COMMUNITY ROLES](./13_ANSIBLE_DYNAMIC_ASSIGNMENTS_AND_ROLES)**:
This repository maintains a fully modularized Ansible playbook system separated into structural roles, environment parameter files, and an adaptive inventory map. The absolute architecture blueprint files and codebase configurations can be reviewed in detail directly on the [Steghub DevOps Cloud Engineering Repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/CONTINUOUS INTEGRATION WITH JENKINS|ANSIBLE|ARTIFACTORY|SONARQUBE|PHP](./14_CONTINUOUS_INTEGRATION_WITH_JENKINS)**:
The complete live directory hierarchy, modularized Ansible inventory maps, custom project files, and automated deployment script manifests for this continuous integration milestone can be reviewed in detail directly on the primary tracking branch at [samuel-systems-eng/Steghub_Devops_Cloud_Engineering](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/AWS CLOUD SOLUTION FOR TWO (2) COMPANY WEBSITES USING REVERSE PROXY TECHNOLOGY](./15_AWS_CLOUD_SOLUTION)**:
The repository is organised into project-specific directories containing implementation files, configuration scripts, architecture documentation and supporting resources developed throughout the StegHub DevOps and Cloud Engineering programme. Explore the [StegHub DevOps and Cloud Engineering GitHub repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering) to access the complete project structure and documentation.

* **[/AUTOMATING INFRASTRUCTURE WITH IAC USING TERRAFORM (part 1)](./16_AUTOMATING_IAC_WITH_TERRAFORM-1)**:
This project forms part of my broader StegHub DevOps & Cloud Engineering portfolio, which documents my practical implementations, configuration files, automation scripts and supporting project evidence for automating infrastructure with IAC using terraform. Explore the complete repository and other completed projects here: [StegHub DevOps and Cloud Engineering GitHub repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering)

* **[/AUTOMATING INFRASTRUCTURE WITH IAC USING TERRAFORM (part 2)](./17_AUTOMATING_IAC_WITH_TERRAFORM-2)**:
Project 17 configuration files, supporting scripts and documentation are maintained in this repository: [Steghub DevOps and Cloud Engineering – GitHub](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering).

* **[/AUTOMATING INFRASTRUCTURE WITH IAC USING TERRAFORM (part 3 - Refactoring)](./18_AUTOMATING_IAC_WITH_TERRAFORM-3)**:
The Project 18 repository is organised into dedicated directories for the Terraform source code, implementation evidence screenshots, self-study notes and detailed project documentation. The complete project structure and published files can be explored in the [Project 18 GitHub directory](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3).