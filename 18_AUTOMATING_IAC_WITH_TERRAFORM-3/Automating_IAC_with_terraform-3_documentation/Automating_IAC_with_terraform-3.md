# Automate Infrastructure With IaC using Terraform 3 (Refactoring)

This project introduces advanced concepts and enhancement of terraform codebase suitable for a team instead of developing AWS Infrastructure code using Terraform and running it from local workstation.

**Complete Terraform modules and codebase for Project 18 can be found [here](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3/Terraform_Source)**

Firstly, we will explore alternative Terraform [backends](https://developer.hashicorp.com/terraform/language/settings/backends/configuration).

## Introducing Backend on S3

Each Terraform configuration can specify a `backend`, which defines where and how operations are performed, where state snapshots are stored, etc. Take a peek into what the states file looks like. It is basically where terraform stores all the state of the infrastructure in `json` format. So far, we have been using the `default backend`, which is the local backend - it requires no configuration, and the states file is stored locally. This mode can be suitable for learning purposes, but it is not a robust solution, so it is better to store it in some more reliable and durable storage.

The second problem with storing this file locally is that, in a team of multiple DevOps engineers, other engineers will not have access to a state file stored locally on your computer.

To solve this, we will need to configure a backend where the state file can be accessed remotely by other DevOps team members. There are plenty of different standard backends supported by Terraform that you can choose from. Since we are already using AWS - we can choose an [S3 bucket as a backend](https://developer.hashicorp.com/terraform/language/settings/backends/s3).

Another useful option that is supported by S3 backend is `State Locking` - it is used to lock your state for all operations that could write state. This prevents others from acquiring the lock and potentially corrupting your state. State Locking feature for S3 backend is optional and requires another AWS service - DynamoDB.

Follow this plan to re-initialize Terraform to use S3 backend:

- Add S3 and DynamoDB resource blocks before deleting the local state file
- Update terraform block to introduce backend and locking
- Re-initialize terraform
- Delete the local `tfstate file` and check the one in S3 bucket
- Add `outputs`
- Run terraform `apply`

To learn how `lock` in `DynamoDB` works, [read here...](https://angelo-malatacca83.medium.com/aws-terraform-s3-and-dynamodb-backend-3b28431a76c1)

### Project 17 baseline

![baseline_01a_project17_PreRefactoring_Backup](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_01_baseline/Automating_IAC_with_terraform-3_01_baseline_01a_project17_PreRefactoring_Backup.png)
See complete terraform baseline codebase for project 17 [here...](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/17_AUTOMATING_IAC_WITH_TERRAFORM-2/Terraform_Source)

### Pre-requisite
```
Terraform expects that both `S3 bucket` and `DynamoDB` resources are already created before we configure the backend.
```
**Important Note:**

#### Backend Bootstrapping and Infrastructure Separation
Before migrating the main Terraform project to remote state management, a separate backend-bootstrap directory is used to provision the resources required by the remote backend.

This approach creates the S3 bucket for storing Terraform state files and the DynamoDB table for state locking independently of the main application infrastructure.

The separation is intentional. It allows the backend resources to be created, validated and managed without triggering deployment of the wider infrastructure, including EC2 instances, load balancers, RDS databases, NAT gateways and other potentially cost-incurring resources.

It also avoids a dependency problem: Terraform needs a functioning backend to manage resources through that backend. Therefore, the initial backend resources must be provisioned independently before the main Terraform configuration is migrated.

Once the `S3 bucket` and `DynamoDB` table have been successfully created and verified, the main project can be configured to use the remote backend. Its Terraform state can then be migrated from local storage to the S3 bucket.

This approach improves cost control, state isolation, operational safety and troubleshooting while retaining the ability to deploy the complete application infrastructure later in Project 18.

**Important distinction:** Backend bootstrapping does not replace the main infrastructure deployment. It prepares the state-management foundation that the main Terraform project will subsequently use.

![backend_01a_backend_bootstrap_directory](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_01a_backend_bootstrap_directory.png)

### 1. Create a file and name it `backend.tf`. Add the below code and replace the name of the S3 bucket you created in previous project.

![create_init_fmt_validate_backend.tf](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_01b_create_init_fmt_validate_backend.tf.png)

```
# Project 18 - Terraform Backend Bootstrap
# Creates the S3 bucket and DynamoDB table required
# for remote Terraform state management.

resource "aws_s3_bucket" "terraform_state" {
  bucket        = "samuel-dev-terraform-p18-state"
  force_destroy = true

  tags = {
    Name        = "Project 18 Terraform State"
    Environment = "Learning"
    Project     = "Steghub Project 18"
  }
}

# Enable versioning to preserve previous state versions.
resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Enable server-side encryption using AES-256.
resource "aws_s3_bucket_server_side_encryption_configuration" "state_encryption" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access to the Terraform state bucket.
resource "aws_s3_bucket_public_access_block" "state_public_access" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB table for Terraform state locking.
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-locks-p18"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "Project 18 Terraform Locks"
    Environment = "Learning"
    Project     = "Steghub Project 18"
  }
}
```
You must be aware that `Terraform` stores secret data inside the state files. Passwords, and secret keys processed by resources are always stored in there. Hence, always enable encryption. Learn more how we achieved [server_side_encryption_configuration](https://docs.aws.amazon.com/AmazonS3/latest/userguide/serv-side-encryption.html).

### 2. Create a DynamoDB table to handle locks and perform consistency checks.

In previous projects, locks were handled with a local file as shown in `terraform.tfstate.lock.info`. Since we now have a team mindset, causing us to configure S3 as our backend to store state file, we will do the same to handle locking.

Therefore, with a cloud storage database like `DynamoDB`, anyone running Terraform against the same infrastructure can use a central location to control a situation where Terraform is running at the same time from multiple different people.

Dynamo DB resource for locking and consistency checking:
```
resource "aws_dynamodb_table" "terraform_locks" {
  name         = "terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  attribute {
    name = "LockID"
    type = "S"
  }
}
```
![backend_01c_backend.tf_details](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_01c_backend.tf_details.png)

![backend_02a_create_init_fmt_validate_provider.tf](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_02a_create_init_fmt_validate_provider.tf.png)

![03a_backend_terraform_plan](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_03a_backend_terraform_plan.png)

![03b_saved_backend_terraform_plan](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_03b_saved_backend_terraform_plan.png)

![_03c_saved_backend_terraform_plan](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_03c_saved_backend_terraform_plan.png)

Now run `terraform apply` to provision resources.

![_04a_terraform_apply_backend_resources_created](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_04a_terraform_apply_backend_resources_created.png)

![04b_success_create_aws_s3_bucket](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_04b_success_create_aws_s3_bucket.png)

![04c_success_create_aws_dynamodb](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_04c_success_create_aws_dynamodb.png)

![04d_dynamodb_details](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_04d_dynamodb_details.png)

![05a_backend_aws_verification](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_05a_backend_aws_verification.png)

![05b_backend_aws_verification](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_05b_backend_aws_verification.png)

### 3. Configure S3 Backend

![06a_create_main_directory_backend.tf_file](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06a_create_main_directory_backend.tf_file.png)

![06b_success_initialise_backend](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06b_success_initialise_backend.png)

### 4. Verify the changes
.tfstatefile is now inside the S3 bucket

![06c_success_tfstatefile_in_s3_bucket](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06c_success_tfstatefile_in_s3_bucket.png)

![06d_success_tfstatefile_in_dynamodb](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06d_success_tfstatefile_in_dynamodb.png)

DynamoDB table which we create has an entry which includes state file status

![06e_tfstatefile_in_dynamodb_explore](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06e_tfstatefile_in_dynamodb_explore.png)

Navigate to the DynamoDB table inside AWS and leave the page open in your browser. Run `terraform plan` and while that is running, refresh the browser and see how the lock is being handled:

![06f_dynamodb_lock_handling](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06f_dynamodb_lock_handling.png)

After terraform plan completes, refresh DynamoDB table.

![6g_dynamodb_after_terraform_plan_disappear_lock](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06g_dynamodb_after_terraform_plan_disappear_lock.png)

![06h_terraform_remote_state_and_local_state_same](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_06h_terraform_remote_state_and_local_state_same.png)
The Python verification result:
```
PASS: Local and remote state contents match.
Only the serial number differs.
```
This shows the S3 backend now holds the same Terraform state information as the original local state. The matching lineage and successful content comparison confirm that the migration action was successful. The remote serial increment from 366 to 367 reflects the state write operation.

### 5. Add Terraform Output

![07a_create_output.tf_file_in_backend_bootstrap_folder](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_07a_create_output.tf_file_in_backend_bootstrap_folder.png)

![08a_create_terraform_plan_for_backend_bootstrap_folder.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_08a_create_terraform_plan_for_backend_bootstrap_folder.png)

### 6. Let us run terraform apply

![08b_success_terraform_apply_for_backend_bootstrap_folder](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_08b_success_terraform_apply_for_backend_bootstrap_folder.png)

![08c_backend_terraform_outputy_for_backend_bootstrap_folder](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_08c_backend_terraform_outputy_for_backend_bootstrap_folder.png)

![09a_terraform_plan_for_main_infrastructure_release_state_lock](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_09a_terraform_plan_for_main_infrastructure_release_state_lock.png)
The end of the terraform plan demonstrates a functioning remote backend as indicated by the DynamoDB Lock acquisition and release.

![10a_terraform_direct_remote_state_read_verification](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_02_backend/Automating_IAC_with_terraform-3_02_backend_10a_terraform_direct_remote_state_read_verification.png)

### Additional information
Learn more on when to use Terraform `Workspaces` or Terraform `Directory` [here](./Automating_IAC_with_terraform-3_self_study/Directory_or_workspaces.md)

## Security Groups refactoring with dynamic block
For repetitive blocks of code you can use dynamic blocks in Terraform, to get to know more how to use them - watch this [video](youtube.com/watch?v=tL58Qt-RGHY&feature=youtu.be)

### Refactor Security Groups creation with dynamic blocks.
```
locals {
  # External Application Load Balancer ingress rules
  ext_alb_ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  # Bastion Host ingress rules
  bastion_ingress_rules = [
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [var.trusted_admin_cidr]
    }
  ]

  # Nginx ingress rules
  nginx_ingress_rules = [
    {
      description     = "HTTPS from External ALB"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.ext-alb-sg.id]
    },
    {
      description     = "SSH from Bastion"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    }
  ]

  # Internal ALB ingress rules
  int_alb_ingress_rules = [
    {
      description     = "HTTPS from Nginx"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.nginx-sg.id]
    }
  ]

  # Webserver ingress rules
  webservers_ingress_rules = [
    {
      description     = "HTTPS from Internal ALB"
      from_port       = 443
      to_port         = 443
      protocol        = "tcp"
      security_groups = [aws_security_group.int-alb-sg.id]
    },
    {
      description     = "SSH from Bastion"
      from_port       = 22
      to_port         = 22
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    }
  ]

  # Data-layer ingress rules
  datalayer_ingress_rules = [
    {
      description     = "NFS from Webservers"
      from_port       = 2049
      to_port         = 2049
      protocol        = "tcp"
      security_groups = [aws_security_group.webserver-sg.id]
    },
    {
      description     = "MySQL from Bastion"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [aws_security_group.bastion_sg.id]
    },
    {
      description     = "MySQL from Webservers"
      from_port       = 3306
      to_port         = 3306
      protocol        = "tcp"
      security_groups = [aws_security_group.webserver-sg.id]
    }
  ]

  # Shared outbound rule for all six security groups
  egress_rule = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}
```
**Note:**
This is not the final `local.tf` codebase. See project 18 `terraform source` for all finalised codebase versions [here](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3/Terraform_Source)

![01a_create_locals.tf_file](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_03_security/Automating_IAC_with_terraform-3_03_security_01a_create_locals.tf_file.png)

![01b_security_groups_dynamic_blocks_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_03_security/Automating_IAC_with_terraform-3_03_security_01b_security_groups_dynamic_blocks_validation.png)
The terraform code above is available in this [repository](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3/Terraform_Source/modules/security)

## EC2 refactoring with `Map` and `Lookup`

Remember, every piece of work you do, always try to make it dynamic to accommodate future changes. [Amazon Machine Image (AMI)](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/AMIs.html) is a regional service which means it is only available in the region it was created. But what if we change the region later, and want to dynamically pick up AMI IDs based on the available AMIs in that region? This is where we will introduce [Map](https://developer.hashicorp.com/terraform/language/functions/map) and [Lookup](https://developer.hashicorp.com/terraform/language/functions/lookup) functions.

`Map` uses a key and value pairs as a data structure that can be set as a default type for variables.
```
variable "images" {
    type = "map"
    default = {
        us-east-1 = "image-1234"
        us-west-2 = "image-23834"
    }
}
```
To select an appropriate AMI per region, we will use a lookup function which has following syntax:
```
lookup(map, key, [default]).
```
Note: A default value is better to be used to avoid failure whenever the map data has no key.
```
resource "aws_instace" "web" {
    ami  = "${lookup(var.images, var.region), "ami-12323"}
}
```
Now, the `lookup` function will load the variable images using the first parameter. But it also needs to know which of the key-value pairs to use. That is where the second parameter comes in. The key `us-east-1` could be specified, but then we will not be doing anything dynamic there, but if we specify the variable for region, it simply resolves to one of the keys. That is why we have used `var.region` in the second parameter.

**Conditional Expressions**

If you want to make some decision and choose some resource based on a condition - you shall use Terraform Conditional Expressions.

In general, the syntax is as following:
```
condition ? true_val : false_val
```
Understand the following snippet of code:
```
resource "aws_db_instance" "read_replica" {
  count               = var.create_read_replica == true ? 1 : 0
  replicate_source_db = aws_db_instance.this.id
}
```
true      #condition equals to 'if true'
?         #means, set to '1`
:         #means, otherwise, set to '0'

![01a_update_locals.tf_with_regional_ami_mapping](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_04_ec2/Automating_IAC_with_terraform-3_94_ec2_01a_update_locals.tf_with_regional_ami_mapping.png)

![01b_update_ami_,apping_bastion_wordpress_tooling_nginx_launch_template](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_04_ec2/Automating_IAC_with_terraform-3_94_ec2_01b_update_ami_,apping_bastion_wordpress_tooling_nginx_launch_template.png)

![01c_fmt_validate_ami_mapping](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_04_ec2/Automating_IAC_with_terraform-3_94_ec2_01c_fmt_validate_ami_mapping.png)

## Refactor Terraform with `Modules`
### Terraform Modules and best practices to structure your .tf codes
By this time, you might have realized how difficult is to navigate through all the Terraform blocks if they are all written in a single long `.tf` file. As a DevOps engineer, you must produce reusable and comprehensive IaC code structure, and one of the tool that Terraform provides out of the box is [Modules](https://developer.hashicorp.com/terraform/language/modules).

`Modules` serve as containers that allow to logically group Terraform codes for similar resources in the same domain (e.g., Compute, Networking, AMI, etc.). One `root module` can call other child modules and insert their configurations when applying Terraform config. This concept makes your code structure neater, and it allows different team members to work on different parts of configuration at the same time.

You can also create and publish your modules to [Terraform Registry](https://registry.terraform.io/browse/modules) for others to use and use someone's modules in your projects.

Module is just a collection of `.tf` and/or `.tf.json` files in a directory.

You can refer to existing child modules from your root module by specifying them as a source, like this:
```
module "network" {
  source = "./modules/network"
}
```
Note that the path to 'network' module is set as relative to your working directory.

Or you can also directly access resource outputs from the modules, like this:
```
resource "aws_elb" "example" {
  # ...

  instances = module.servers.instance_ids
}
```
In the example above, you will have to have module 'servers' to have output file to expose variables for this resource.

### Refactor project using `Modules`

Break down your Terraform codes to have all resources in their respective modules. Combine resources of a similar type into directories within a 'modules' directory, for example, like this:
```
- modules
  - ALB
  - EFS
  - RDS
  - Autoscaling
  - compute
  - VPC
  - security
```
Each module shall contain following files:

- main.tf (or %resource_name%.tf) file(s) with resources blocks
- outputs.tf (optional, if you need to refer outputs from any of these resources in your root module)
- variables.tf (as we learned before - it is a good practice not to hard code the values and use variables)
It is also recommended to configure providers and backends sections in separate files.

**Note:** It is not compulsory to use this naming convention.

After you have given it a try, you can check out this repository

It is not compulsory to use this naming convention for guidiance or to fix your errors.

In the configuration sample from the repository, you can observe two examples of referencing the module:

a. Import module as a source and have access to its variables via var keyword:
```
module "VPC" {
  source = "./modules/VPC"
  region = var.region
  ...
  ```
b. Refer to a module's output by specifying the full path to the output variable by using `module.%module_name%.%output_name%` construction:
```
subnets-compute = module.network.public_subnets-1
```
**Complete the Terraform configuration**

Complete the rest of the codes yourself, so, the resulted configuration structure in your working directory may look like this:
```
└── PBL
    ├── modules
    |   ├── ALB
    |     ├── ... (module .tf files, e.g., main.tf, outputs.tf, variables.tf)
    |   ├── EFS
    |     ├── ... (module .tf files)
    |   ├── RDS
    |     ├── ... (module .tf files)
    |   ├── autoscaling
    |     ├── ... (module .tf files)
    |   ├── compute
    |     ├── ... (module .tf files)
    |   ├── network
    |     ├── ... (module .tf files)
    |   ├── security
    |     ├── ... (module .tf files)
    ├── main.tf
    ├── backends.tf
    ├── providers.tf
    ├── data.tf
    ├── outputs.tf
    ├── terraform.tfvars
    └── variables.tf
```
**However, in Project 18 the following structure has been developed:**
```
PBL/
├── backend-bootstrap/       # Separate Terraform root module
├── backend.tf               # Remote S3 backend configuration
├── main.tf                  # Root module calling child modules
├── variables.tf
├── locals.tf
├── outputs.tf
├── terraform.tfvars
└── modules/
    ├── networking/
    ├── security/
    ├── compute/
    ├── autoscaling/
    ├── alb/
    ├── efs/
    └── rds/

Each module has `main.tf, `variables.tf` and `output.tf` files.
```
![01a_pre_module_refactoring_resources](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_01a_pre_module_refactoring_resources.png)

**Networking module**
![02a_networking_module_dependency_analysis](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_02a_networking_module_dependency_analysis.png)

![02b_networking_module_initial_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_02b_networking_module_initial_validation.png)

![02c_networking_module_integrated_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_02c_networking_module_integrated_validation.png)

**Security group module**
![03a_security_group_external_references](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_03a_security_group_external_references.png)

![03b_security_module_inputs](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_03b_security_module_inputs.png)

![03c_security_module_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_03c_security_module_validation.png)

**Alb module**
![04_alb_module_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_04_alb_module_validation.png)

**EFS module**
![05_efs_module_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_05_efs_module_validation.png)

**RDS module**
![06_rds_module_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_06_rds_module_validation.png)

**Compute module**
![07a_compute_module_standalone_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_07a_compute_module_standalone_validation.png)

![07b_compute_module_root_integration_validation](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_07b_compute_module_root_integration_validation.png)

![07c_compute_module_post_archive_validation.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_07c_compute_module_post_archive_validation.png)

**Complete Terraform modules and codebase for Project 18 can be found [here](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3/Terraform_Source)**


#### Instantiating the Modules

![08a_terraform_initialise_backend](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08a_terraform_initialise_backend.png)

#### Run terraform plan

![08b_terraform_root_deployment_plan](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08b_terraform_root_deployment_plan.png)

#### Run terraform apply

![08c_terraform_apply](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08c_terraform_apply.png)

![08d_terraform_apply_complete](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08d_terraform_apply_complete.png)

#### Run terraform state list (after terraform apply)

![08e_terraform_statelist-1_after_Apply](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08e_terraform_statelist-1_after_Apply.png)

![08f_terraform_statelist-2_after_Apply](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_08f_terraform_statelist-2_after_Apply.png)

#### Completed end-to-end validation
**Nginx, tooling, wordpress target groups healthy**
![09a_nginx_tooling_wordpress_target_groups_healthy](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09a_nginx_tooling_wordpress_target_groups_healthy.png)

**Website endpoint accessible**
![09b_website_endpoint_accessible](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09b_website_endpoint_accessible.png)

**Wordpress website**

![09c_install_wordpress_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09c_install_wordpress_website.png)

![09d_wordpress_website_install_details](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09d_wordpress_website_install_details.png)

![09e_wordpress_install_complete](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09e_wordpress_install_complete.png)

![09f_wordpress_login_details.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09f_wordpress_login_details.png)

![09g_wordpress_login_dashboard](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09g_wordpress_login_dashboard.png)

![09h_wordpress_login_secure_https_connection.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_09h_wordpress_login_secure_https_connection.png)

**Tooling website**

![10a_register_tooling_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10a_register_tooling_website.png)

![10b_login_tooling_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10b_login_tooling_website.png)

![10c_tooling_website_secure.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10c_tooling_website_secure.png)

![10d_register_new-user_tooling_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10d_register_new-user_tooling_website.png)

![10e_login_new-user_tooling_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10e_login_new-user_tooling_website.png)

![10f_ekwosam_login_tooling_website](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10f_ekwosam_login_tooling_website.png)

![10g_secure_ekwosam_login_tooling_website.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_10g_secure_ekwosam_login_tooling_website.png)

**AWS Screenshots**

![11a_aws_screenshots_vpc_details.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11a_aws_screenshots_vpc_details.png)

![11b_aws_screenshots_vpc__subnets_details](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11b_aws_screenshots_vpc__subnets_details.png)

![11c_aws_screenshots_vpc__internet_gateway_details](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11c_aws_screenshots_vpc__internet_gateway_details.png)

![11d_aws_screenshots_vpc__security_groups.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11d_aws_screenshots_vpc__security_groups.png)

![11e_aws_screenshots_dynamodb_after_apply](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11e_aws_screenshots_dynamodb_after_apply.png)

![11f_aws_screenshots_rds](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11f_aws_screenshots_rds.png)

![11g_aws_screenshots_rds_details.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11g_aws_screenshots_rds_details.png)

![11h_aws_screenshots_efs.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11h_aws_screenshots_efs.png)

![11i_aws_screenshots_efs_access_points.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11i_aws_screenshots_efs_access_points.png)

![11j_aws_screenshots_route53_hosted_zone.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11j_aws_screenshots_route53_hosted_zone.png)

![11k_aws_screenshots_ec2_instances.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11k_aws_screenshots_ec2_instances.png)

![11l_aws_screenshots_launch_template.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11l_aws_screenshots_launch_template.png)

![11m_aws_screenshots_loadbalancers.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11m_aws_screenshots_loadbalancers.png)

![11n_aws_screenshots_nginx_target_healthy.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11n_aws_screenshots_nginx_target_healthy.png)

![11o_aws_screenshots_tooling_target_healthy.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11o_aws_screenshots_tooling_target_healthy.png)

![11p_aws_screenshots_wordpress_target_healthy](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11p_aws_screenshots_wordpress_target_healthy.png)

![11q_aws_screenshots_auto_scaling_groups](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_11q_aws_screenshots_auto_scaling_groups.png)

#### Run terraform destroy

![12a_terraform_destroy_plan.](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_12a_terraform_destroy_plan.png)

![12b_terraform_destroy_complete](../Automating_IAC_with_terraform-3_images/Automating_IAC_with_terraform-3_05_modules/Automating_IAC_with_terraform-3_05_modules_12b_terraform_destroy_complete.png)

## Conclusion

We have been able to develop and refactor AWS Infrastructure as Code with Terraform.

**Complete Terraform modules and codebase for Project 18 can be found [here](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/18_AUTOMATING_IAC_WITH_TERRAFORM-3/Terraform_Source)**