"""A tiny AWS Lambda function: greet the caller and report the order total.

Lambda calls lambda_handler(event, context) once per request.
Run this file directly to test it on your own computer.
"""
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


if __name__ == "__main__":
    sample = {
        "body": json.dumps({
            "name": "Alex",
            "items": [
                {"item": "Sourdough", "price": 4.50, "qty": 2},
                {"item": "Croissant", "price": 2.20, "qty": 3},
            ],
        })
    }
    print(lambda_handler(sample, None))
    print(lambda_handler({}, None))
