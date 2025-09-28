import logging
import sys
from .config import cfg
from .rabbit_consumer import RabbitConsumer

def main():
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(name)s - %(message)s",
        handlers=[logging.StreamHandler(sys.stdout)]
    )
    log = logging.getLogger("notification-service")
    log.info("Starting notification service")
    consumer = RabbitConsumer(cfg.rabbitmq_url, cfg.rabbitmq_queue)
    try:
        consumer.start_consuming()
    except KeyboardInterrupt:
        log.info("Interrupted, exiting.")
    except Exception as e:
        log.exception("Fatal error, stopping: %s", e)

if __name__ == "__main__":
    main()
