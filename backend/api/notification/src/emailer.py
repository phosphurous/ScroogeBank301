import smtplib
import logging
from email.message import EmailMessage
from string import Template
from pathlib import Path
from typing import Optional, Dict
from .config import cfg

log = logging.getLogger(__name__)

TEMPLATE_PATH = Path(__file__).resolve().parents[0] / ".." / "templates" / "email_template.txt"

def load_template() -> Template:
    try:
        text = TEMPLATE_PATH.read_text()
    except Exception:
        # Fallback inline template
        text = ("Hello ${name},\n\n"
                "You have a new notification:\n\n"
                "Title: ${title}\n"
                "Message:\n${message}\n\n"
                "Regards,\nNotification Service")
    return Template(text)

T = load_template()

def compose_message(to_addr: str, subject: str, payload: Dict) -> EmailMessage:
    msg = EmailMessage()
    body = T.safe_substitute(payload)
    msg.set_content(body)
    msg["Subject"] = f"{cfg.email_subject_prefix} {subject}"
    msg["From"] = cfg.email_from
    msg["To"] = to_addr
    return msg

def send_email(to_addr: str, subject: str, payload: Dict, fail_silently: bool = False) -> bool:
    """
    Sends an email. Returns True if successful, False otherwise.
    """
    msg = compose_message(to_addr, subject, payload)

    try:
        log.debug("Connecting to SMTP %s:%s", cfg.smtp_host, cfg.smtp_port)
        if cfg.smtp_port == 465:
            server = smtplib.SMTP_SSL(cfg.smtp_host, cfg.smtp_port, timeout=20)
        else:
            server = smtplib.SMTP(cfg.smtp_host, cfg.smtp_port, timeout=20)
            server.ehlo()
            server.starttls()
            server.ehlo()
        server.login(cfg.smtp_username, cfg.smtp_password)
        server.send_message(msg)
        server.quit()
        log.info("Email sent to %s", to_addr)
        return True
    except smtplib.SMTPAuthenticationError as e:
        log.error("SMTP authentication failed: %s", e)
        if not fail_silently:
            raise
    except Exception as e:
        log.exception("Failed to send email: %s", e)
        if not fail_silently:
            raise
    return False
