# Terraform Environment Separation: Workspaces and Directory-Based Approach

## 1. Introduction

Terraform supports different approaches to managing multiple environments, such as `Development`, `Testing`, `Staging` and `Production`.
```
Two common approaches are:

1. Terraform Workspaces and
2. Directory-Based Environment Separation.
```
Both approaches help isolate environments, but they differ in how configurations and state files are organised.

## 2. Terraform Workspaces

Terraform workspaces allow multiple state instances to be maintained using the same Terraform configuration directory.
```
Typical structure:

terraform-project/
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf
└── modules/
```
**Example workspaces:**
- default
- development
- testing
- production
```
Each workspace maintains a separate state. The configuration files are shared, although variables and workspace-aware expressions can be used to distinguish environments.
```
**Useful commands:**

- terraform workspace list
- terraform workspace show
- terraform workspace new development
- terraform workspace select development
- terraform workspace delete development

**Applications:**
- Managing environments that use essentially the same infrastructure design.
- Separating state for `development`, `testing` and `production`.
- Reducing duplication where environments share a common configuration.

**Limitations:**
- Workspaces do not automatically provide separate credentials, access controls or infrastructure.
- Different environments can become difficult to manage when their configurations vary substantially.
- Selecting the wrong workspace can result in operations against the wrong environment.

## 3. Directory-Based Environment Separation

This approach uses separate directories for each environment. Each directory can contain its own Terraform configuration, variables, provider settings and backend configuration.
```
Typical structure:

terraform-environments/
├── modules/
│   ├── networking/
│   ├── compute/
│   └── security/
│
├── development/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── backend.tf
│
├── testing/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── backend.tf
│
└── production/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── backend.tf
```
The environment directories can reuse shared modules while maintaining independent root configurations and state.

**Applications:**
- Environments with significantly different infrastructure requirements.
- Production environments requiring stronger separation.
- Projects needing independent deployment schedules, configurations or backend arrangements.

**Limitations:**
- More directories and configuration files to maintain.
- Some duplication may occur if shared modules and common configurations are not organised carefully.
- Changes to shared modules must be tested against all environments.

## 4. Key Differences

Feature | Workspaces | Directory-based
--------|------------|-----------------
Configuration |	Shared	|Separate root configurations
State	|Separate per workspace	|Separate per directory/backend
Variables	|Can vary by workspace|	Independently defined
Infrastructure |Design	generally similar|	Can differ substantially
Complexity	|Simpler initially	|More structural organisation
Environment isolation	|Primarily state isolation	|Greater configuration and backend separation

## 5. Choosing an Approach

- Use workspaces when environments share substantially the same infrastructure configuration and differ mainly in `state` and `variable` values.
- Use separate directories when environments require independent configurations, different deployment controls or stronger operational separation.
- For larger projects, a combination of shared Terraform modules and separate environment root directories can provide a good balance between reuse and isolation.

## 6. Conclusion

Terraform Workspaces and Directory-Based Environment Separation are both useful environment-management approaches.

The appropriate choice depends on the degree of similarity between environments, operational independence and the required level of separation.