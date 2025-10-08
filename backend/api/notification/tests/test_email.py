import json
from pathlib import Path
from src.emailer import send_email

# Load a sample message (so you don’t hardcode in test)
sample = json.loads(Path(__file__).parent.joinpath("sample_message.json").read_text())

ok = send_email(
    to_addr=sample["to"],
    subject=sample["subject"],
    payload=sample["payload"],
    fail_silently=False
)

print("✅ Email sent successfully" if ok else "❌ Email send failed")
