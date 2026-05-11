# Frontend Dashboard

The Angular dashboard is a minimal local-lab view over the Flask API.

## Run Locally

For the Docker Desktop demo path, start `compose.yaml` and open:

```text
http://localhost:4200
```

The production dashboard is served by Nginx in the `dblab-frontend` container.
It proxies `/health` and `/api/*` to the `dblab-api` service and shows direct
links to API, Prometheus, Grafana, Rundeck, Kibana, and Elasticsearch.

For development outside containers, start the Flask API in one PowerShell
session:


```powershell
python -m pip install -e ./api
make api-run
```

Install and run the frontend in another PowerShell session:

```powershell
cd frontend
npm install
npm start
```

Open:

```text
http://localhost:4200
```

The development server uses `frontend/proxy.conf.json` to forward `/health`
and `/api/*` to `http://127.0.0.1:5000`, so no Flask CORS change is required.
The API base URL is configured in `frontend/src/environments/environment.ts`.
If you change `API_PORT` for the Flask API, update the proxy target before
running the dashboard.

## Views

- Health summary from `GET /health`.
- Instance list from `GET /api/instances`.
- Backup list from `GET /api/backups`.
- Fixed backup action from `POST /api/instances/<instance_id>/backup`.

## Limitations

This is a small operational dashboard for a local prototype. It does not include
authentication, routing, or complex state management.
