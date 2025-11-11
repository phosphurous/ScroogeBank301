import json, os
import urllib.request

POWER_AUTOMATE_URL = os.environ.get("TEAMS_WEBHOOK_URL")

def handler(event, context):
    #Print alarm info
    # print("Full event:", json.dumps(event, indent=2))

    #Extract SNS message payload
    sns_message_raw = event["Records"][0]["Sns"]["Message"]
    # Convert string to dict
    alarm_data = json.loads(sns_message_raw)  

    #Extract alarm fields
    alarm_name = alarm_data.get("AlarmName", "Unknown Alarm")
    state = alarm_data.get("NewStateValue", "UNKNOWN")
    reason = alarm_data.get("NewStateReason", "No reason provided")
    region = alarm_data.get("Region", "unknown-region")
    account_id = alarm_data.get("AWSAccountId", "unknown-account")

    alarm_arn = f"arn:aws:cloudwatch:{region}:{account_id}:alarm:{alarm_name}"

    # Minimal Adaptive Card
    # adaptive_card = {
    #     "$schema": "http://adaptivecards.io/schemas/adaptive-card.json",
    #     "type": "AdaptiveCard",
    #     "version": "1.5",
    #     "body": [
    #         {"type": "TextBlock", "text": "Alarm: TestAlarm", "wrap": True},
    #         {"type": "TextBlock", "text": "State: ALARM", "wrap": True},
    #         {"type": "TextBlock", "text": "Reason: Threshold crossed: 85.0 > 80.0", "wrap": True}
    #     ]
    # }
    message = (
        f"<b>Alarm:</b> {alarm_name}<br>"
        f"<b>State:</b> {state}<br>"
        f"<b>Reason:</b> {reason}<br>"
        f"<b>Resource:</b> {alarm_arn}"
    )

    # Wrap in a variable for Power Automate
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
    except Exception as e:
        print("Teams POST failed:", str(e))
        raise