# Security Policy

Cloud Mastery is a learning repository. It does not ship running software. Security still matters here, because learners copy our commands and configurations.

## What to report

- A command or configuration that exposes a system to attack (for example, a storage bucket made public without warning).
- A real secret, key, password or account ID committed by mistake.
- A lab that creates paid resources without a cost warning or cleanup steps.
- A link that points to a malicious or hijacked website.

## How to report

Use GitHub's private vulnerability reporting: open the **Security** tab of [ckgiri/cloud-mastery](https://github.com/ckgiri/cloud-mastery) and choose **Report a vulnerability**.

Do not open a public issue for a leaked secret. A public issue makes the secret easier to find.

## What happens next

1. The maintainer confirms the report within 7 days.
2. Leaked secrets are removed and the history is cleaned where possible.
3. Unsafe content is fixed or removed.
4. You are credited in the fix, unless you prefer not to be.

## Rules for contributors

- Use placeholders such as `<your-access-key>` for every secret.
- Never weaken security to make a lab easier without explaining the risk.
- Mark educational configurations that are not production-ready.
