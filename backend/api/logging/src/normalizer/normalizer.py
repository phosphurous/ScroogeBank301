from datetime import datetime

class Normalizer:
    @staticmethod
    def normalize_message(msg):
        return {
            "source": msg.get("source"),
            "sender": msg.get("sender"),
            "recipients": msg.get("recipients", []),
            "timestamp": datetime.fromisoformat(msg.get("timestamp")) if isinstance(msg.get("timestamp"), str) else msg.get("timestamp"),
            "message_body": msg.get("message_body"),
            "attachments": msg.get("attachments", []),
            "metadata": {
                "subject": msg.get("subject"),
                "chat_id": msg.get("chat_id"),
                "message_id": msg.get("message_id")
            }
        }
