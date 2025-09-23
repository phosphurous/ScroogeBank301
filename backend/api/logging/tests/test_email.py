from src.utils.email_ingestor import EmailIngestor

def test_email_fetch():
    ingestor = EmailIngestor(server="imap.gmail.com")
    emails = ingestor.fetch_emails()

    print(f"Fetched {len(emails)} emails.")
    for e in emails[:5]:  # Show only first 5
        print("=" * 50)
        print(f"From: {e['sender']}")
        print(f"To: {e['recipients']}")
        print(f"Subject: {e['subject']}")
        print(f"Date: {e['timestamp']}")
        print(f"Body (first 200 chars): {e['body'][:200]}")
        print("=" * 50)

if __name__ == "__main__":
    test_email_fetch()
