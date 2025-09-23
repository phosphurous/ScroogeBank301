import imaplib
import email
from src.config import EMAIL_USER, EMAIL_PASSWORD
from src.logger import logger


class EmailIngestor:
    def __init__(self, server="imap.gmail.com"):
        self.server = server

    def fetch_emails(self):
        logger.info("Connecting to IMAP server...")
        mail = imaplib.IMAP4_SSL(self.server)
        mail.login(EMAIL_USER, EMAIL_PASSWORD)
        mail.select("inbox")
        result, data = mail.search(None, "ALL")
        mail_ids = data[0].split()
        emails = []

        for id in mail_ids:
            result, msg_data = mail.fetch(id, "(RFC822)")
            for response_part in msg_data:
                if isinstance(response_part, tuple):
                    msg = email.message_from_bytes(response_part[1])

                    # Extract body safely
                    body = ""
                    if msg.is_multipart():
                        for part in msg.walk():
                            content_type = part.get_content_type()
                            content_disposition = str(part.get("Content-Disposition"))

                            # Skip attachments
                            if "attachment" in content_disposition:
                                continue

                            if content_type == "text/plain":
                                payload = part.get_payload(decode=True)
                                if payload:
                                    body += payload.decode(errors="ignore")
                    else:
                        payload = msg.get_payload(decode=True)
                        if payload:
                            body = payload.decode(errors="ignore")

                    emails.append(
                        {
                            "sender": msg["from"],
                            "recipients": msg["to"],
                            "subject": msg["subject"],
                            "body": body,
                            "timestamp": msg["date"],
                        }
                    )
        return emails
