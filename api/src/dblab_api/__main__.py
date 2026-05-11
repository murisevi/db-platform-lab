from __future__ import annotations

import os

from dblab_api.app import create_app
from dblab_api.config import load_config


def main() -> None:
    config = load_config()
    host = os.environ.get("API_HOST", config.values["API_HOST"])
    port = int(os.environ.get("API_PORT", config.values["API_PORT"]))
    app = create_app(config)
    app.run(host=host, port=port)


if __name__ == "__main__":
    main()
