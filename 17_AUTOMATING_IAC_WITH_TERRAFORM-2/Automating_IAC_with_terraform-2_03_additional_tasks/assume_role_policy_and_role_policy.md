# Difference Between Assume Role Policy and Role Policy

## Introduction

In AWS Identity and Access Management (IAM), roles are vital for securely delegating permissions across users, applications, and services without sharing long-term credentials. Every IAM role relies on two distinct policy types: the Assume Role Policy and the Role Policy. Understanding how these two policies work together is essential for maintaining proper access control and security within an AWS environment.

## Assume Role Policy

### Definition

An Assume Role Policy (commonly referred to as a Trust Policy) is a JSON document attached to an IAM role that dictates who is permitted to use the role. Rather than granting access to AWS resources, this policy establishes a trust relationship between the role and trusted entities—such as AWS services (like EC2 or Lambda), IAM users, or roles from other AWS accounts.

### Key Points

- Purpose: Controls which principals are trusted to assume the role.  

- Format: JSON document.  

Components:  
-  Principal: Identifies the trusted entity allowed to assume the role (e.g., an AWS service, an IAM user, or another role).  
- Action: Specifies the AWS Security Token Service (STS) action required to assume the role—typically sts:AssumeRole (or sts:AssumeRoleWithWebIdentity / sts:AssumeRoleWithSAML for federated access).  
- Condition: Optional rules that enforce extra security checks (such as requiring Multi-Factor Authentication or an External ID) before the role can be assumed.

**Example**
```
json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::123456789012:role/OtherRole"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
```
In the example above, the Assume Role Policy establishes trust with OtherRole, allowing it to temporarily assume this role and receive temporary security credentials.

## Role Policy

### Definition

A Role Policy (also called a Permissions Policy, which can be either an AWS-managed, customer-managed, or inline policy) is a JSON document that defines what the role is allowed or denied to do once it has been assumed. It governs the actual permissions the role has over specific AWS services and resources.

### Key Points

- Purpose: Defines the actions the role can perform after it is assumed.  
- Format: JSON document.  

Components:  
-  Effect: Explicitly grants (Allow) or restricts (Deny) access.  
- Action: Lists the specific API operations permitted or denied (e.g., s3:ListBucket, ec2:StartInstances).  
- Resource: Specifies the exact AWS resources the actions apply to using Amazon Resource Names (ARNs). Note that Role Policies do not contain a Principal element because the role itself is the implicit principal.  
- Condition: Optional constraints that specify when the permissions take effect (e.g., restricting access by IP address or resource tags).  

**Example**
```
json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket",
        "s3:GetObject"
      ],
      "Resource": [
        "arn:aws:s3:::example-bucket",
        "arn:aws:s3:::example-bucket/*"
      ]
    }
  ]
}
```
In the example above, the Role Policy grants the assumed role permission to list the contents of example-bucket and download objects stored inside it.

## Key Differences

Aspect | Assume Role Policy (Trust Policy) | Role Policy (Permissions Policy)
-------|----------|------------------------
Purpose| Specifies who can assume the role. | Specifies what the role can access and do.
Policy Type| Resource-based policy attached directly to the role. | Identity-based policy (Managed or Inline) attached to the role.
Entities Involved| Requires a Principal element (users, services, or other roles). | Does not use a Principal element; applies to the role itself.
Actions Include| STS assumption actions (e.g., sts:AssumeRole). | AWS service API actions (e.g., s3:GetObject, ec2:RunInstances).
Scope | Controls entry into the role. | Controls resource access once inside the role.
Example Use Case| Allowing an EC2 instance or cross-account user to assume the role. | Granting the role read/write access to an S3 bucket or DynamoDB table.

## Conclusion

Mastering the distinction between an `Assume Role Policy` and a `Role Policy` is key to implementing the principle of least privilege in `AWS IAM`. Simply put, the `Assume Role Policy` acts as the gatekeeper deciding who can wear the hat, while the `Role Policy` determines what tasks they are permitted to perform while wearing it. Together, they enable secure, temporary, and auditable access across your cloud infrastructure.