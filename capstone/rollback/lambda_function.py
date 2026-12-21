import os
import boto3

client = boto3.client("elbv2")

def handler(event, context):
    listener = os.environ["LISTENER_ARN"]
    stable = os.environ["STABLE_TARGET_GROUP_ARN"]
    response = client.modify_listener(
        ListenerArn=listener,
        DefaultActions=[{
            "Type": "forward",
            "ForwardConfig": {"TargetGroups": [{"TargetGroupArn": stable, "Weight": 100}]},
        }],
    )
    return {"status": "rolled_back", "listener_arn": listener,
            "stable_target_group_arn": stable, "response": response.get("Listeners", [{}])[0].get("ListenerArn")}
