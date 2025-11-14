import json
import os
import urllib.request

POWER_AUTOMATE_URL = os.environ.get("TEAMS_WEBHOOK_URL")

def lambda_handler(event, context):
    # CloudWatch direct invocation structure
    # Print for debugging
    # print("Full event:", json.dumps(event, indent=2))
    
    # Extract alarm data directly from event
    alarm_data = event.get("alarmData", {})
    previous_state = event.get("previousState", {})
    configuration = event.get("configuration", {})
    
    # Extract alarm fields
    alarm_name = alarm_data.get("alarmName", "Unknown Alarm")
    state = alarm_data.get("state", {}).get("value", "UNKNOWN")
    reason = alarm_data.get("state", {}).get("reason", "No reason provided")
    
    # Get region and account from configuration
    configuration_data = configuration.get("metrics", [{}])[0] if configuration.get("metrics") else {}
    region = event.get("region", "unknown-region")
    account_id = event.get("accountId", "unknown-account")
    
    alarm_arn = f"arn:aws:cloudwatch:{region}:{account_id}:alarm:{alarm_name}"
    
    # Format message for Teams
    message = (
        f"<b>Alarm:</b> {alarm_name}<br>"
        f"<b>State:</b> {state}<br>"
        f"<b>Reason:</b> {reason}<br>"
        f"<b>Resource:</b> {alarm_arn}"
    )
    
    # Wrap in payload for Power Automate
    payload = {
        "MessageJSON": message,
    }
    
    # Send to Teams
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url=POWER_AUTOMATE_URL,
        data=data,
        headers={"Content-Type": "application/json"},
        method="POST"
    )
    
    try:
        with urllib.request.urlopen(req) as resp:
            print("Teams response status:", resp.status)
            return {
                'statusCode': 200,
                'body': json.dumps('Notification sent to Teams')
            }
    except Exception as e:
        print("Teams POST failed:", str(e))
        raise