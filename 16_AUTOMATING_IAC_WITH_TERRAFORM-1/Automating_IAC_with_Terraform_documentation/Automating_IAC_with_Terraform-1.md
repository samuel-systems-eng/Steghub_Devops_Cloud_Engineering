# AUTOMATING INFRASTRUCTURE WITH IAC USING TERRAFORM (part 1)

This project automates the process of building AWS infrastructure using Terraform. A drawing of the architecture is shown below:

![Deployment_architecture_project_16](../Automating_IAC_with_Terraform_images/Deployment_architecture_project_16.png)

## Prerequisites
Prerequisites before you begin writing Terraform code:

* Set up Terraform CLI as per [this instruction](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)

- Configure [AWS CLI](https://aws.amazon.com/cli/)

* Create an `IAM user`, name it `terraform` (ensure that the user has only programatic access to your AWS account) and grant this user `AdministratorAccess` permissions.

* Search IAM > Users > Create user > Attach policies directly!

![ubuntu_version_working_directory](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_01_ubuntu_version_working_directory.png)

![AWS_CLI_installed](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_02_AWS_CLI_installed.png)

![nstalled_terraform](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_03_installed_terraform.png)

![create_terraform_user](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04a_create_terraform_user.png)

![create_terraform_group_policy](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04b-2_create_terraform_group_policy.png)

![review_create_terraform_user](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04c_review_create_terraform_user.png)

![success_created_terraform_user](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04d_success_created_terraform_user.png)

![terraform_IAM_permissions](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04e-2_terraform_IAM_permissions.png)

![create_terraform_access_key](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04f_create_terraform_access_key.png)

![tag_page_create_terraform_access_key](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_04g_tag_page_create_terraform_access_key.png)

Copy the `secret access key` and `access key` ID. Save them in a notepad temporarily.

* Create the Access Key
* Copy the secret access key and access key ID
- Configure programmatic access from your workstation to connect to AWS using the access keys copied above and a Python SDK (boto3). You must have Python 3.6 or higher on your workstation.

For easier authentication configuration - use [AWS CLI](https://aws.amazon.com/cli/) with `aws configure` command.
```
ekwosam@CLAIRE-PC:~$ aws configure list --profile terraform
NAME       : VALUE                    : TYPE             : LOCATION
profile    : terraform                : manual           : --profile
access_key : ****************FCIT     : shared-credentials-file :
secret_key : ****************UsKb     : shared-credentials-file :
region     : eu-north-1               : config-file      : ~/.aws/config
ekwosam@CLAIRE-PC:~$
ekwosam@CLAIRE-PC:~$
```
```
ekwosam@CLAIRE-PC:~$ cat ~/.aws/credentials
[terraform]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
ekwosam@CLAIRE-PC:~$
```
**Install boto3**

![install_and_confirm_boto3](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_05_install_and_confirm_boto3.png)

- Create an [S3 bucket](https://docs.aws.amazon.com/AmazonS3/latest/userguide/Welcome.html) to store Terraform state file. You can name it something like `"******-dev-terraform-bucket"`
(Note: S3 bucket names must be unique within a region partition, you can read about S3 bucken naming [in this article](https://docs.aws.amazon.com/AmazonS3/latest/userguide/bucketnamingrules.html)). This bucket will be used from Project-17 onwards.

![create_S3_bucket](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_06a_create_S3_bucket.png)

![create_S3_bucket_block_public_access](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_06b_create_S3_bucket_block_public_access.png)

![create_S3_bucket_versioning](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_06c_create_S3_bucket_versioning.png)

![create_S3_bucket_enable_bucket_key](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_06d_create_S3_bucket_enable_bucket_key.png)

![success_create_S3_bucket](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_06e_success_create_S3_bucket.png)

When you have configured authentication and installed `boto3`, make sure you can programmatically access your AWS account by running following commands in the python prompt:
```
>python

(boto3-env) ekwosam@CLAIRE-PC:~$ python3 - <<'PY'
import boto3

s3 = boto3.resource('s3')

for bucket in s3.buckets.all():
    print(bucket.name)
PY
samuel-dev-terraform-bucket
(boto3-env) ekwosam@CLAIRE-PC:~$ aws s3 ls
2026-11-30 16:45:14 samuel-dev-terraform-bucket
(boto3-env) ekwosam@CLAIRE-PC:~$
```
You shall see your previously created S3 bucket name - `-dev-terraform-bucket`

![success_confirm_S3_bucket_access_using_boto3](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_07a_success_confirm_S3_bucket_access_using_boto3.png)

![success_confirm_S3_bucket_access_using_boto3](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_01_prerequisites/Automating_IAC_with_terraform-1_01_prerequisites_07b_success_confirm_S3_bucket_access_using_boto3.png)

#### Important reference notes

Writing quality and successful Terraform projects consists of the following:

- Your understanding of your goal (desired AWS infrastructure end state)
- Your knowledge of the IaC technology used (in this case - Terraform)
- Your ability to effectively use up to date Terraform documentation [here](https://developer.hashicorp.com/terraform/language)

Note the following Terraform-specific terminologies:

[Attribute](https://developer.hashicorp.com/terraform/docs/glossary#attribute)
[Resource](https://developer.hashicorp.com/terraform/docs/glossary#resource)
[Interpolations](https://developer.hashicorp.com/terraform/docs/glossary#interpolation)
[Argument](https://developer.hashicorp.com/terraform/docs/glossary#argument)
[Providers](https://developer.hashicorp.com/terraform/language/providers)
[Provisioners](https://developer.hashicorp.com/terraform/language/provisioners)
[Input Variables](https://developer.hashicorp.com/terraform/docs/glossary#variables)
[Output Variables](https://developer.hashicorp.com/terraform/docs/glossary#output-values)
[Module](https://developer.hashicorp.com/terraform/docs/glossary#module)
[Data Source](https://developer.hashicorp.com/terraform/docs/glossary#data-source)
[Local Values](https://developer.hashicorp.com/terraform/language/v1.1.x/configuration-0-11/locals)
[Backend](https://developer.hashicorp.com/terraform/docs/glossary#backend)

Another important concept `data type`. This is a general programing concept, it refers to how data represented in a programming language and defines how a compiler or interpreter can use the data.

Common data types are:

- Integer
- Float
- String
- Boolean, etc.

#### Best practices
- Ensure that every resource is tagged using multiple key-value pairs.
- Try to write reusable code, avoid hard coding values wherever possible. (For learning purpose, we will start by hard coding, but gradually refactor our work to follow best practices).

## VPC | Subnets | Security Groups

### Create a directory structure

Open your Visual Studio Code and:

- Create a folder called PBL

- Create a file in the folder, name it `main.tf`

![create_PBL_directory](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_01_create_PBL_directory.png)

### Provider and VPC resource section

- Add AWS as a provider, and a resource to create a VPC in the main.tf file.
Provider block informs Terraform that we intend to build infrastructure within AWS.
Resource block will create a VPC.

![terraform_aws_main-tf_config](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_02_terraform_aws_main-tf_config.png)
**Note:** You can change the configuration above to create your VPC in other region that is closer to you. The same applies to all configuration snippets that will follow. `Stockholm` region (eu-north-1) was selected for this project with three availability zones.

At this stage, we only have one provider in our `main.tf` file. So, `Terraform` will just download plugin for `AWS provider`. Lets accomplish this with `terraform init` command as seen in the below demonstration.

![success_terraform_init](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_03_success_terraform_init.png)

![create_vpc_cidr_main-tf](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_04_create_vpc_cidr_main-tf.png)

![success_terraform_validate](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_05_success_terraform_validate.png)

#### Observations:
Notice that a new directory has been created: `.terraform\....` This is where Terraform keeps plugins. Generally, it is safe to delete this folder. It just means that you must execute terraform `init` again, to download them.

Moving on, let us create the only resource we just defined. `aws_vpc`. First check to see what `terraform` intends to create before we tell it to go ahead and create it.

- Run `terraform plan`
- Confirm changes planned, then execute `terraform apply`

![terraform_plan_1-to-add](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_06a_terraform_plan_1-to-add.png)

![success_terraform_apply_vpc_created](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_07a_success_terraform_apply_vpc_created.png)

![confirm_terraform_apply_vpc_created](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_07b_confirm_terraform_apply_vpc_created.png)

**Observations:**
A new file is created `terraform.tfstate`. This is how Terraform keeps itself up to date with the exact state of the infrastructure. It reads this file to know what already exists, what should be added, or destroyed based on the entire terraform code that is being developed.

Observing closely, another file was created during planning and apply but this file gets deleted immediately - `terraform.tfstate.lock.info`. This is what Terraform uses to track, who is running its code against the infrastructure at any point in time. This is very important for teams working on the same Terraform repository at the same time. The lock prevents a user from executing Terraform configuration against the same infrastructure when another user is doing the same - it allows to avoid duplicates and conflicts.

Its content is usually like this. (We will discuss more about this later)
```
{
  "ID":"e5e5ad0e-9cc5-7af1-3547-77bb3ee0958b",
  "Operation":"OperationTypePlan","Info":"",
  "Who":"dare@Dare","Version":"0.13.4",
  "Created":"2020-10-28T19:19:28.261312Z",
  "Path":"terraform.tfstate"
}
```
It is a `json` format file that stores information about a user: user's ID, what operation he/she is doing, timestamp, and location of the state file.

### Subnets resource section
According to our architectural design, we require 6 subnets:

- 2 public
- 2 private for webservers
- 2 private for data layer

Let us create the first 2 public subnets.

Add below configuration to the `main.tf` file:
```
# Create public subnet 1
resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "172.16.0.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "eu-north-1a"
}

# Create public subnet 2
resource "aws_subnet" "public2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "172.16.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "eu-north-1b"
}
```

![add_public_subnet_to_main-tf](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_08a_add_public_subnet_to_main-tf.png)

We are creating 2 subnets, therefore declaring 2 resource blocks - one for each of the subnets.
We are using the `vpc_id` argument to interpolate the value of the VPC id by setting it to `aws_vpc.main.id`. This way, `Terraform` knows inside which VPC to create the subnet.

![terraform_plan_add_public_subnet](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_08b_terraform_plan_add_public_subnet.png)

![success_terraform_apply_add_two_public_subnets](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_08c_success_terraform_apply_add_two_public_subnets.png)

![confirm_terraform_apply_add_two_public_subnets](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_08d_confirm_terraform_apply_add_two_public_subnets.png)

**Observations:**
- Hard coded values: Remember our best practice hint from the beginning? Both the availability_zone and cidr_block arguments are hard coded. We should always endeavour to make our work dynamic.

- Multiple Resource Blocks: Notice that we have declared multiple resource blocks for each subnet in the code. This is bad coding practice. We need to create a single resource block that can dynamically create resources without specifying multiple blocks. Imagine if we wanted to create 10 subnets, our code would look very clumsy. So, we need to optimize this by introducing a count argument.

## Improving code through refactoring

First, destroy the current infrastructure. Since we are still in development, this is totally fine. Otherwise, DO NOT DESTROY an infrastructure that has been deployed to production.

To destroy whatever has been created run `terraform destroy` command, and type `yes` after evaluating the plan.

![terraform_plan_destroy_3-to-destroy](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_09a_terraform_plan_destroy_3-to-destroy.png)

![success_terraform_destroy](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_02_VPC_resources/Automating_IAC_with_terraform-1_02_VPC_resources_09b_success_terraform_destroy.png)

### Fixing The Problems By Code Refactoring
Fixing Hard Coded Values: We will introduce variables, and remove hard coding.

- Starting with the provider block, declare a variable named `region`, give it a `default value`, and update the provider section by referring to the declared variable.
```
variable "region" {
  default = "eu-north-1"
}

provider "aws" {
  region  = var.region
  profile = "terraform"
}
```
![introduce_variable_region](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_01_introduce_variable_region.png)

- Do the same to `cidr` value in the `vpc block`, and all the other arguments.
```
variable "vpc_cidr" {
  default = "172.16.0.0/16"
}

variable "enable_dns_support" {
  default = true
}

variable "enable_dns_hostnames" {
  default = true
}
```
![refactor_cidr_dns_hostname_and_support](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_02_refactor_cidr_dns_hostname_and_support.png)

**Note:** `classiclink` has been ommitted because it has been retired.
```
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames
}
```
#### Fixing multiple resource blocks:
This is where things become a little tricky. It's not complex, we are just going to introduce some interesting concepts `Loops & Data sources`

Terraform has a functionality that allows us to pull data which exposes information to us. For example, every region has Availability Zones (AZ). Different regions have from 2 to 4 Availability Zones.

With over 20 geographic regions and over 70 AZs served by AWS, it is impossible to keep up with the latest information by hard coding the names of AZs. Hence, we will explore the use of Terraform's Data Sources to fetch information outside of Terraform. In this case, from AWS

Let us fetch Availability zones from AWS, and replace the hard coded value in the subnet's availability_zone section.
```
data "aws_availability_zones" "available" {
  state = "available"
}
```
![refactor_availability_zone](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_03_refactor_availability_zone.png)

- To make use of this new data resource, we will need to introduce a count argument in the subnet block: Something like this.
```
resource "aws_subnet" "public" {
  count = 2

  vpc_id                  = aws_vpc.main.id
  cidr_block              = "172.16.1.0/24"
  map_public_ip_on_launch = true

  availability_zone = data.aws_availability_zones.available.names[count.index]
}
```
![refactor_subnets_creation](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_04_refactor_subnets_creation.png)

Let us quickly understand what is going on here.

- The count tells us that we need 2 subnets. Therefore, Terraform will invoke a loop to create 2 subnets.
- The data resource will return a list object that contains a list of AZs. Internally, Terraform will receive the data like this
```
["eu-north-1a", "eu-north-1b"]
```
Each of them is an index, the first one is `index 0`, while the other is `index 1`. If the data returned had more than 2 records, then the index numbers would continue to increment.

Therefore, each time Terraform goes into a loop to create a subnet, it must be created in the retrieved AZ from the list. Each loop will need the index number to determine what AZ the subnet will be created. That is why we have data.aws_availability_zones.available.names[count.index] as the value for availability_zone. When the first loop runs, the first index will be 0, therefore the AZ will be eu-central-1a. The pattern will repeat for the second loop.

But we still have a problem. If we run Terraform with this configuration, it may succeed for the first time, but by the time it goes into the second loop, it will fail because we still have cidr_block hard coded. The same cidr_block cannot be created twice within the same VPC. So, we have a little more work to do.

#### Let's make cidr_block dynamic.
We will introduce a function `cidrsubnet()` to make this happen. It accepts 3 parameters.
```
cidrsubnet(prefix, newbits, netnum)
```
Let us use it first by updating the configuration, then we will explore its internals.

![refactor_cidr_block_dynamic](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_05_refactor_cidr_block_dynamic.png)

A closer look at cidrsubnet - this function works like an algorithm to dynamically create a subnet CIDR per AZ. Regardless of the number of subnets created, it takes care of the cidr value per subnet.

Its parameters are `cidrsubnet(prefix, newbits, netnum)`

- The `prefix` parameter must be given in CIDR notation, same as for VPC.

- The `newbits` parameter is the number of additional bits with which to extend the prefix. For example, if given a prefix ending with `/16` and a newbits value of 4, the resulting subnet address will have length `/20`.

- The `netnum` parameter is a whole number that can be represented as a binary integer with no more than newbits binary digits, which will be used to populate the additional bits added to the prefix

You can experiment how this works by entering the `terraform console` and keep changing the figures to see the output.

- On the terminal, run terraform console
- Type cidrsubnet("172.16.0.0/16", 4, 0)
- Hit enter
- See the output
- Keep changing the numbers and see what happens.
- To get out of the console, type exit

![cidr_subnet_block_calculation](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_06_cidr_subnet_block_calculation.png)

#### The final problem to solve is removing hard coded count value.
If we cannot hard code a value we want, then we will need a way to dynamically provide the value based on some input. Since the data resource returns all the AZs within a region, it makes sense to count the number of AZs returned and pass that number to the count argument.

To do this, we can introuduce length() function, which basically determines the length of a given list, map, or string.

Since `data.aws_availability_zones.available` names returns a list like ["eu-north-1a", "eu-north-1b", "eu-north-1c"] we can pass it into a lenght function and get number of the AZs.
```
length(["eu-north-1a", "eu-north-1b", "eu-north-1c"])
```
Open up terraform console and try it

![cidr_subnet_block_calculation_adjusted_to_8](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_06b_cidr_subnet_block_calculation_adjusted_to_8.png)

Now we can simply update the public subnet block like this

![refactor_cidr_block_with_length_function](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_07_refactor_cidr_block_with_length_function.png)

**Observations:**
What we have now, is sufficient to create the subnet resource required. But if you observe, it is not satisfying our business requirement of just 2 subnets. The length function will return number 3 to the count argument, but what we actually need is 2.

Now, let us fix this.

- Declare a variable to store the desired number of public subnets, and set the default value
```
variable "preferred_number_of_public_subnets" {
  default = 2
}
```
![refactor_prefered_number_of_subnets](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_08_refactor_prefered_number_of_subnets.png)

Next, update the count argument with a condition. Terraform needs to check first if there is a desired number of subnets. Otherwise, use the data returned by the lenght function. See how that is presented below.
```
count = var.preferred_number_of_public_subnets == null ? length(data.aws_availability_zones.available.names) : var.preferred_number_of_public_subnets
```
![refactor_prefered_subnets_number_with_conditional_expression](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_09_refactor_prefered_subnets_number_with_conditional_expression.png)

Now lets break it down:

- The first part `var.preferred_number_of_public_subnets == null `checks if the value of the variable is set to null or has some value defined.

- The second part `? and length(data.aws_availability_zones.available.names)` means, if the first part is true, then use this. In other words, if preferred number of public subnets is null (Or not known) then set the value to the data returned by lenght function.

- The third part `: and var.preferred_number_of_public_subnets means`, if the first condition is false, i.e preferred number of public subnets is not null then set the value to whatever is definied in var.preferred_number_of_public_subnets

Now the entire configuration should now look like this

![uccess_refactored_config_validated](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_10_success_refactored_config_validated.png)
```
variable "region" {
  default = "eu-north-1"
}

variable "vpc_cidr" {
  default = "172.16.0.0/16"
}

variable "enable_dns_support" {
  default = true
}

variable "enable_dns_hostnames" {
  default = true
}

variable "preferred_number_of_public_subnets" {
  default = 2
}

provider "aws" {
  region  = var.region
  profile = "terraform"
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames
}

resource "aws_subnet" "public" {
  count = var.preferred_number_of_public_subnets == null ? length(data.aws_availability_zones.available.names) : var.preferred_number_of_public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index)
  map_public_ip_on_launch = true

  availability_zone = data.aws_availability_zones.available.names[count.index]
}
```
![refactored_code](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_03_code_refactoring/Automating_IAC_with_terraform-1_03_code_refactoring_11_refactored_code.png)

## Introducing variables.tf & terraform.tfvars
Instead of having a long lisf of variables in `main.tf` file, we can actually make our code a lot more readable and better structured by moving out some parts of the configuration content to other files.

We will put all variable declarations in a separate file and provide non default values to each of them

-Create a new file and name it `variables.tf`
- Copy all the variable declarations into the new file.
- Create another file, name it `terraform.tfvars`
- Set values for each of the variables.

![success_new_variables.tf_file](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_01_success_new_variables.tf_file.png)

**Maint.tf**
![main.tf_without_variables](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_02a_main.tf_without_variables.png)

![main.tf_without_variables](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_02b_main.tf_without_variables.png)
**Note:** main.tf file is devoid of `variables`.

**terraform.tfvars**
```
region                            = "eu-north-1"
vpc_cidr                          = "172.16.0.0/16"
enable_dns_support                = true
enable_dns_hostnames              = true
preferred_number_of_public_subnets = 2
```
![new_variables.tfvars_file](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_03_success_new_variables.tfvars_file.png)

![success_terraform_three_file_configuration_validatation](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_04_success_terraform_three_file_configuration_validatation.png)

Run `terraform plan` and ensure everything works

![terraform_plan_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_05_terraform_plan_three_file_configuration.png)
**Note:**
1. Terraform retrieved the available Availability Zones from AWS.
2. The preferred subnet count of 2 was respected, despite three available zones available.

Run `terraform apply` to create the resources

![success_terraform_apply_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_06_success_terraform_apply_three_file_configuration.png)

![terraform_state_list_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_06b_terraform_state_list_three_file_configuration.png)

![terraform_full_state_list_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_07a_terraform_full_state_list_three_file_configuration.png)

![terraform_full_state_show_subnet_one_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_07b_terraform_full_state_show_subnet_one_three_file_configuration.png)

![terraform_full_state_show_subnet_two_three_file_configuration](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_07c_terraform_full_state_show_subnet_two_three_file_configuration.png)

![confirmed_AWS_terraform_VPC](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_08a_confirmed_AWS_terraform_VPC.png)

![confirmed_AWS_terraform_subnet-1](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_08b_confirmed_AWS_terraform_subnet-1.png)

![confirmed_AWS_terraform_subnet-0](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_08c_confirmed_AWS_terraform_subnet-0.png)

**Note:**
We should try changing the value of `preferred_number_of_public_subnets` variable to `null` and notice how many subnets get created.

![terraform_dynamically_calculates_subnets_with_null_default](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_09_terraform_dynamically_calculates_subnets_with_null_default.png)

Notice that `Terraform` proposes to create 1 additional subnet. Since there are 3 available subnets in the `Stockholm` region selected for this project and we already have two existing subnets already created, when the `preferred subnet` was set to `null`, `Terraform` proposed to create one additional subnet to ensure three subnets is created for each of the three availability zones in this region.

![terraform_creates_3rd_subnet_dynamically](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_10a_terraform_creates_3rd_subnet_dynamically.png)

![confirmed_AWS_console_terraform_created_3rd_subnet_dynamically](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_10b_confirmed_AWS_console_terraform_created_3rd_subnet_dynamically.png)

![terraform_state_list_tracking_created_3rd_subnet](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_10c_terraform_state_list_tracking_created_3rd_subnet.png)

Run `terraform destroy` to delete all resources created

![success_terraform_destroy](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_11_success_terraform_destroy.png)

![confirmed_terraform_destroy](../Automating_IAC_with_Terraform_images/Automating_IAC_with_terraform-1_04_variables-tf/Automating_IAC_with_terraform-1_04_variables-tf_11b_confirmed_terraform_destroy.png)

## Conclusion
This implementation has demonstrated how to create and delete AWS Network Infrastructure programmatically with `Terraform`.
