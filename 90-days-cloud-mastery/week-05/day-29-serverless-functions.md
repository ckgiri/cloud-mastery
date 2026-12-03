# What Are Serverless Functions?

> **Day:** 29 of 90 · **Time:** 90 minutes · **Level:** Beginner to Intermediate
> **Previous:** [Day 28](../week-04/day-28-managed-databases.md) · **Next:** [Day 30: Comparing AWS, Google Cloud and Azure](day-30-comparing-cloud-providers.md)
>
> **Cost warning:** functions are billed per request and per unit of run time. All three providers include a monthly free allowance that covers this lab. Delete the function afterwards anyway.

## Learning Objectives

After this lesson you will be able to:

- Explain what a serverless function is and how it is billed.
- Name event sources that trigger functions.
- Write and test a function locally in Python.
- Deploy it to AWS Lambda with a public HTTPS URL, then remove it.

## 1. Simple Explanation

A **serverless function** is a small piece of code that the cloud runs **only when something happens**: an HTTP request, a file upload, a message, a timer.

You upload the code. You do not create or patch any server. When no events arrive, nothing runs and you pay nothing for compute.

AWS calls it **Lambda**. Google Cloud calls it **Cloud Run functions**. Azure calls it **Azure Functions**.

## 2. Real-Life Example

A serverless function is like a taxi compared with owning a car. You pay only for the trip. You do not pay for parking, servicing or insurance while it waits. But you also wait a moment for the taxi to arrive the first time (a **cold start**), and you cannot keep it for a week-long road trip (time limits).

## 3. Why Do We Need It?

- Many tasks are small and occasional: resize an uploaded image, send a welcome email, run a report every night.
- Keeping a VM running all day for a task that runs 200 times a day wastes money and adds patching work.
- Functions scale automatically: 1 request or 1,000 at the same moment.

## 4. How Does It Work?

```mermaid
sequenceDiagram
    participant E as Event source (HTTP, file upload, timer)
    participant P as Provider
    participant F as Your function
    E->>P: Event happens
    P->>P: Find or start a runtime environment (cold start if none is warm)
    P->>F: Call handler(event, context)
    F-->>P: Return result
    P-->>E: Response (for HTTP)
    Note over P: Billed for the run time and the request
```

1. You upload code with a **handler**: the function the provider calls.
2. You connect a **trigger**.
3. When the event arrives, the provider runs your handler in a short-lived environment.
4. Environments may be reused for later events (warm), or created fresh (cold start, which adds delay).
5. You pay per request and per duration, scaled by the memory you choose.

## 5. Important Components

| Concept | AWS Lambda | Cloud Run functions | Azure Functions |
| --- | --- | --- | --- |
| HTTP trigger | Function URL or API Gateway | Built-in HTTPS endpoint | HTTP trigger |
| File upload trigger | S3 event | Cloud Storage event (Eventarc) | Blob trigger |
| Schedule | EventBridge Scheduler | Cloud Scheduler | Timer trigger |
| Permissions | Execution role | Service account | Managed identity |
| Logs | CloudWatch Logs | Cloud Logging | Application Insights / Azure Monitor |

| Term | Meaning in plain English |
| --- | --- |
| Handler | The function the platform calls for each event. |
| Event | The data describing what happened, passed to the handler. |
| Cold start | Extra delay when a new environment must be started. |
| Timeout | Maximum run time. Lambda allows up to 15 minutes. |
| Concurrency | How many copies run at the same time. |
| Execution role | The IAM role (Day 27) the function uses to call other services. |

## 6. Technical Explanation

- **Stateless:** do not rely on files or memory surviving between calls. Store state in a database or bucket.
- **Limits** differ: maximum run time, memory, package size and request size. Check them before choosing functions for a job.
- **Cost shape:** functions are cheap for spiky or low traffic. At high, steady traffic, containers or VMs can be cheaper.
- **Containers as a middle ground:** Cloud Run, AWS App Runner/Fargate and Azure Container Apps run whole containers on a serverless model (Day 46 onward).
- **Security:** a public function URL with `--auth-type NONE` can be called by anyone, including bots. Add authentication or an API gateway for real apps.

## 7. Practical Example

A bakery's website lets customers upload a photo for a custom cake.

- An S3 upload triggers a function that resizes the photo and saves a thumbnail.
- A nightly schedule triggers a function that emails the next day's order list.

Both run a few hundred times a month. Running them as functions costs almost nothing and needs no server.

## 8. Commands and Code

The function code is in [code/day-29/lambda_function.py](code/day-29/lambda_function.py):

```python
import json


def lambda_handler(event, context):
    # Behind a function URL or API Gateway, the HTTP body arrives as a JSON string.
    body = json.loads(event.get("body") or "{}")
    name = body.get("name", "guest")
    items = body.get("items", [])
    total = round(sum(item["price"] * item["qty"] for item in items), 2)

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"message": f"Hello, {name}", "total": total}),
    }
```

Test it locally first (tested on Ubuntu 22.04, Python 3.10):

```bash
python3 lambda_function.py
```

Deploy to AWS Lambda with a public URL:

> Untested in the reference environment: needs an AWS account. Commands follow the AWS CLI reference. The public URL is for learning only.

```bash
REGION=ap-south-1

# 1. Execution role that lets Lambda write logs
cat > lambda-trust.json <<'EOF'
{"Version": "2012-10-17",
 "Statement": [{"Effect": "Allow", "Principal": {"Service": "lambda.amazonaws.com"}, "Action": "sts:AssumeRole"}]}
EOF
ROLE_ARN=$(aws iam create-role --role-name cm-lambda-role \
  --assume-role-policy-document file://lambda-trust.json --query Role.Arn --output text)
aws iam attach-role-policy --role-name cm-lambda-role \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
sleep 10   # new roles take a few seconds to become usable

# 2. Package and create the function
zip function.zip lambda_function.py
aws lambda create-function --region $REGION --function-name cm-hello \
  --runtime python3.12 --handler lambda_function.lambda_handler \
  --role $ROLE_ARN --zip-file fileb://function.zip

# 3. Public HTTPS URL (no authentication: learning only)
URL=$(aws lambda create-function-url-config --region $REGION --function-name cm-hello \
  --auth-type NONE --query FunctionUrl --output text)
aws lambda add-permission --region $REGION --function-name cm-hello \
  --statement-id public-url --action lambda:InvokeFunctionUrl \
  --principal "*" --function-url-auth-type NONE

# 4. Call it
curl -s -X POST "$URL" -H "Content-Type: application/json" \
  -d '{"name":"Alex","items":[{"item":"Sourdough","price":4.5,"qty":2}]}'
```

## 9. Expected Output

Local test:

```text
{'statusCode': 200, 'headers': {'Content-Type': 'application/json'}, 'body': '{"message": "Hello, Alex", "total": 15.6}'}
{'statusCode': 200, 'headers': {'Content-Type': 'application/json'}, 'body': '{"message": "Hello, guest", "total": 0}'}
```

From the deployed URL:

```text
{"message": "Hello, Alex", "total": 9.0}
```

The first call may take noticeably longer than later calls. That is the cold start.

## 10. Real-World Application

- Image and video processing on upload.
- Webhooks from payment providers and GitHub.
- Scheduled jobs replacing cron servers (Day 15).
- Glue code between cloud services, such as reacting to an alarm.

## 11. Common Mistakes

- **Long-running work in functions.** Jobs near the timeout belong in containers or batch services.
- **Storing state in the function's memory or `/tmp`.**
- **Public URLs with no authentication** left running.
- **Giving the execution role broad permissions** such as `AdministratorAccess`.
- **Forgetting the logs**, which are where errors appear (CloudWatch Logs on AWS).

## 12. Security and Best Practices

- Least-privilege execution role per function.
- Secrets from a secrets manager or encrypted environment variables, never in the code.
- Authenticate HTTP endpoints for anything real: IAM auth, an API gateway with tokens, or a sign-in provider.
- Set a reserved concurrency limit so a flood of requests cannot run up a large bill.

## 13. Hands-on Exercise

1. Run the function locally. Add a 10% discount when the total is above 20, and test it.
2. Deploy it to Lambda and call it three times. Compare the first call's time with the next two (`curl -w "%{time_total}\n"`).
3. Find its logs in CloudWatch Logs.
4. Clean up.

## Cleanup

```bash
aws lambda delete-function --region $REGION --function-name cm-hello
aws iam detach-role-policy --role-name cm-lambda-role \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws iam delete-role --role-name cm-lambda-role
aws logs delete-log-group --region $REGION --log-group-name /aws/lambda/cm-hello
```

## 14. Knowledge Check

1. When does a serverless function run?
2. How are functions billed?
3. What is a cold start?
4. Why must functions be stateless?
5. Name one job that does not suit functions.

<details>
<summary>Answers</summary>

1. Only when a trigger sends an event, such as an HTTP request, file upload or schedule.
2. Per request and per run time, scaled by memory.
3. The extra delay when the platform starts a new environment for your code.
4. Environments can be created and destroyed at any time, so memory and local files may not survive between calls.
5. Long-running jobs beyond the timeout, or steady very high traffic where containers or VMs are cheaper.

</details>

## 15. Summary

- Functions run code on events. No servers to manage.
- You pay per request and duration, with a free monthly allowance.
- Keep functions small, stateless and least-privilege.
- Watch for cold starts, time limits and public URLs.

## 16. Further Learning

- [AWS Lambda developer guide](https://docs.aws.amazon.com/lambda/latest/dg/welcome.html)
- [Cloud Run functions documentation](https://cloud.google.com/functions/docs)
- [Azure Functions overview](https://learn.microsoft.com/azure/azure-functions/functions-overview)
- Next: [Day 30: Comparing AWS, Google Cloud and Azure](day-30-comparing-cloud-providers.md)
