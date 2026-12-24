# REMEDIATION PROJECT 17

## Overview
This section addresses issues raised based on project 17 assessment and feedback.
Detailed snapshots of remediation implementations can be found [here](./Remediation-terraform-2_02_images)

## 1. Terraform Source Code and Repository Structure
All original Terraform configuration files, Bash scripts, variable definitions, provider configurations and outputs for this project is available on this GitHub repository. [Find here...](https://github.com/samuel-systems-eng/Steghub_Devops_Cloud_Engineering/tree/main/17_AUTOMATING_IAC_WITH_TERRAFORM-2/Terraform_Source)

 Sensitive files, including Terraform state files, private keys, credentials and confidential variable files are excluded.
 Provide a sanitised `terraform.tfvars.example` file and an appropriate `.gitignore`.

**Github repository**
![ithub_terraform_source](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_19a_github_terraform_source.png)

**gitignore file**
![create_gitignore_file](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_06a_create_gitignore_file.png)

**sanitised terraform.tfvars.example file**
![example.tf_master_password_removed](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09d_example.tf_master_password_removed.png)

## 2. Security and Access Management
SSH access was permitted to the bastion host from a trusted administrative IP (/32) address demonstrating a more secure implementation.

![update_bastion.tf_security_rule](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_04a_update_bastion.tf_security_rule.png)

## 3. Database Credential Management
A more secure approach to credential management using AWS Secrets Manager was adopted with restricted IAM permissions for retrieving the required credentials.

Since sensitive information can be exposed through Terraform state, some actions taken to secure sensitive information included:
- Exclude .tfstate files from `GitHub` using `gitignore` (see above)
- Exclude .tfvars files containing real values
- Exclude Terraform plan files and private keys
- Publish a sanitised `terraform.tfvars.example`
- Keep actual credentials out of the published source repository.

Moreover, a separate `IAM` application instance profile was created for applications that need to access `RDS` credentials and separated from IAM infrastructure permissions required by `nginx` and `bastion`. Only the application role receives permission to retrieve the `RDS` secret from Secrets Manager.
This prevents infrastructure instances from receiving unnecessary access to database credentials.

**IAM role for wordpress and tooling**

![create_dedicated_IAM_role_for_wordpress_tooling_instances](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_08a_create_dedicated_IAM_role_for_wordpress_tooling_instances.png)

![success_separated_IAM_role_for_wordpress_tooling_instances](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_08b_success_separated_IAM_role_for_wordpress_tooling_instances.png)

**RDS managed password implementation**

![rds_managed_master_password](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09a_rds_managed_master_password.png)

![09b_variable.tf_master_password](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09b_variable.tf_master_password.png)

**IAM policy and retrieval**

![09f_roles.tf_IAM_secret_manager_policy](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09f_roles.tf_IAM_secret_manager_policy.png)

![09g_roles.tf_limit_retrieval_to_specific_IAM_secret](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09g_roles.tf_limit_retrieval_to_specific_IAM_secret.png)

**Wordpress and tooling use `Secrets Manager`**

![10b_wordpress_gets_credentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10b_wordpress_gets_credentials_from_secrets_manager.png)

![10c_tooling_gets_credentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10c_tooling_gets_credentials_from_secrets_manager.png)

![10d_tooling.sh_gets_redentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10d_tooling.sh_gets_redentials_from_secrets_manager.png)

**Secure database credential retrieval using AWS Secrets Manager**

The original implementation passed the RDS master username and password to application instances through Terraform user-data, using Base64 encoding. Base64 is an encoding mechanism, not encryption, and therefore does not provide adequate protection for database credentials.

This revised implementation uses Amazon RDS managed master credentials in AWS Secrets Manager. WordPress and Tooling EC2 instances receive the RDS secret ARN and retrieve the credentials at startup using their dedicated application IAM role.
A narrowly scoped IAM policy grants that role permission to call `secretsmanager:GetSecretValue` on the specific Project 17 RDS secret. This removes the need to pass the database password through Terraform user-data.

Terraform state must still be protected because it can contain sensitive infrastructure information, including secret-related values.


## 4. Documentation Accuracy and Consistency

**Final variables.tf configurations**

![final_variable.tf_configuration](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_09h_final_variable.tf_configuration.png)

**Final `rds.tf` configurations**

![final_rds.tf_configuration](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10e_final_rds.tf_configuration.png)

**Final input configurations**

![final_configuration_terraform_tfvars_example_file](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_05b_final_configuration_terraform_tfvars_example_file.png)

####  Authoritative Terraform configuration

The `Terraform source files` published in the Project 17 Terraform_Source directory constitute the authoritative final configuration for all Project 17 infrastructure implementation activities. They reflect the final configuration adopted following troubleshooting and validation. Earlier unsuccessful configuration values are retained only as evidence of the issues encountered and the corrective actions taken.


## 5. End-to-End Infrastructure Validation

The evidence below demonstrate both the WordPress and Tooling applications were accessible through their respective HTTPS domains.

The end-to-end deployment validation demonstrated successful database connectivity through the Tooling application registration process, shared-storage integration through the mounting of the same EFS file system by the WordPress and Tooling instances, and application request routing through the respective load balancers. Both websites were successfully accessed through their HTTPS domains, demonstrating that the deployed infrastructure and applications functioned as intended.

### Wordpress website validation

![wordpress_website_installation](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15a_wordpress_website_installation.png)

![wordpress_install_site_details](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15b_wordpress_install_site_details.png)

![success_wordpress_install](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15c_success_wordpress_install.png)

![success_wordpress_login](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15d_success_wordpress_login.png)

![success_wordpress_login_secure](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15e_success_wordpress_login_secure.png)

![success_wordpress_sample_page](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_15f_success_wordpress_sample_page.png)

### Tooling website validation

![tooling_website_online](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16b_tooling_website_online.png)

![tooling_website_registration](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16d_tooling_website_registration.png)

![tooling_website_online_https](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16c_tooling_website_online_https.png)

![tooling_target_group_healthy](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16a_tooling_target_group_healthy.png)

![tooling_website_login_page](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16f_tooling_website_login_page.png)

![tooling_website_access](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_16e_tooling_website_access.png)

### Shared storage integration (EFS mount)

![wordpress_gets_credentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10b_wordpress_gets_credentials_from_secrets_manager.png)

![tooling_gets_credentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10c_tooling_gets_credentials_from_secrets_manager.png)

![tooling.sh_gets_redentials_from_secrets_manager](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_10d_tooling.sh_gets_redentials_from_secrets_manager.png)

## 6. Terraform Best Practices

1. Evidence of the following commands and their outcomes is shown below:
```
    - terraform fmt -check
    - terraform init
    - terraform validate
    - terraform plan
    - terraform apply
```
![success_terraform_init_and_validation](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12a_success_terraform_init_and_validation.png)

![success_terraform_plan](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12b_success_terraform_plan.png)

![success_terraform_apply](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_12c_success_terraform_apply.png)

2. The snapshot below demonstrate that running terraform plan after a successful deployment produced no unintended infrastructure changes.

![terraform_post_deployment_drift_no_changes](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_17a_terraform_post_deployment_drift_no_changes.png)

3. The following Terraform cleanup is evidenced below:

![terraform_destroy_plan](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18a_terraform_destroy_plan.png)

![terraform_destroy_apply_completed](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18b_terraform_destroy_apply_completed.png)

![confirm_terraform_destroy](../Remediation-terraform-2_02_images/Remediation-terraform-2_02_images_18c_confirm_terraform_destroy.png)

## 7. Professional Development and LinkedIn

My learning experience on LinkedIn, highlighting the architecture implemented, the challenges encountered, troubleshooting approach and the lessons learnt are well documented. See original implementation Linkedin post [here](https://lnkd.in/p/eWHNmC8Z) and remediation Linkedin post [here](https://lnkd.in/p/eA7mqmbE).

## 8. Conclusion

This remediation implementations strengthen Terraform knowledge, technical due diligence, security consciousness, infrastructure reproducibility and readiness for professional DevOps and Cloud Engineering responsibilities.