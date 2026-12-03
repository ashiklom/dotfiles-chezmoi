---
name: terraform
description: Use this skill when working with Terraform or OpenTofu on AWS, especially IAM roles, STS/AssumeRole session durations, Lambda or EC2 credential vending, or NASA-related infrastructure (GMAO, SMCE, SMDC). Covers default region selection and the AWS role-chaining 1-hour session limit.
---

# Terraform / OpenTofu on AWS

## CLI

Use whichever of `terraform` or `tofu` is installed (`command -v terraform tofu`).
If the repository pins one (e.g., `.terraform-version`, `.opentofu-version`, CI config, or a README), use that.
Before finishing, run `fmt -recursive` and `validate` with the chosen CLI.

## Region

When working on repositories related to NASA data (e.g., anything related to GMAO, SMCE, SMDC, etc.), if no region is specified or obvious from the context, default to region `us-west-2`.
Otherwise, prompt the user for the region.

## AWS Role Chaining: 1-Hour Session Limit

**Role chaining** is when credentials from an assumed role are used to assume another role.
This includes Lambda functions (execution role) and EC2 instances (instance profile) calling `sts:AssumeRole`, and cross-account Role A → Role B.

With role chaining, AWS caps the session at **1 hour (3600 s)**, regardless of the target role's `max_session_duration` or the `DurationSeconds` requested.
Requesting more fails at runtime with:

```
ValidationError: The requested DurationSeconds exceeds the 1 hour session limit for roles assumed by role chaining.
```

| Scenario | Max session duration |
|----------|---------------------|
| IAM user assumes role | Role's `MaxSessionDuration` (up to 12 h) |
| Role chaining (role assumes role) | **1 h**, hard AWS limit |
| `GetFederationToken` | 36 h (IAM user); 1 h (root) |

### Validate at plan time

When a role will be assumed via role chaining (e.g., a Lambda that vends credentials), constrain the duration with a variable validation so the error surfaces at plan time instead of at runtime:

```hcl
variable "session_duration_seconds" {
  type        = number
  description = "Duration of temporary credentials in seconds (900-3600). Limited to 1 hour because the role is assumed via role chaining."
  default     = 3600

  validation {
    condition     = var.session_duration_seconds >= 900 && var.session_duration_seconds <= 3600
    error_message = "Session duration must be between 900 and 3600 seconds. AWS limits role chaining to 1 hour regardless of MaxSessionDuration."
  }
}

resource "aws_iam_role" "target_role" {
  name                 = "${var.project_name}-target-role"
  max_session_duration = var.session_duration_seconds
  assume_role_policy   = data.aws_iam_policy_document.target_assume.json
}
```

If a design needs sessions longer than 1 hour, flag it to the user rather than silently configuring a longer duration.
Options are to accept the limit and refresh credentials in long-running clients (usually best), or to remove the chaining (e.g., grant permissions directly to the execution role, or use resource policies such as S3 bucket policies).

References:
[role chaining](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_terms-and-concepts.html#iam-term-role-chaining),
[max session duration](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_use.html#id_roles_use_view-role-max-session),
[AssumeRole API](https://docs.aws.amazon.com/STS/latest/APIReference/API_AssumeRole.html).
