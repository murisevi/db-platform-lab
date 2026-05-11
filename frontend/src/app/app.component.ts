import { Component, OnInit } from '@angular/core';
import { finalize } from 'rxjs';

import { Backup, ApiHealth, Instance } from './models';
import { BackupListComponent } from './components/backup-list/backup-list.component';
import { HealthSummaryComponent } from './components/health-summary/health-summary.component';
import { InstanceListComponent } from './components/instance-list/instance-list.component';
import { BackupsService } from './services/backups.service';
import { HealthService } from './services/health.service';
import { InstancesService } from './services/instances.service';

@Component({
  selector: 'dblab-root',
  standalone: true,
  imports: [BackupListComponent, HealthSummaryComponent, InstanceListComponent],
  template: `
    <main class="shell">
      <header>
        <div>
          <p>db-platform-lab</p>
          <h1>Database Operations Dashboard</h1>
        </div>
        <button type="button" (click)="loadAll()" [disabled]="loadingAny">Refresh</button>
      </header>

      <dblab-health-summary
        [health]="health"
        [instances]="instances"
        [loading]="healthLoading || instancesLoading"
        [error]="healthError || instancesError"
      />

      <section class="links" aria-label="Service links">
        @for (link of serviceLinks; track link.label) {
          <a [href]="link.href" target="_blank" rel="noreferrer">{{ link.label }}</a>
        }
      </section>

      <dblab-instance-list
        [instances]="instances"
        [loading]="instancesLoading"
        [error]="instancesError"
        [busyInstanceId]="busyInstanceId"
        [actionMessage]="actionMessage"
        (backup)="runBackup($event)"
      />

      <dblab-backup-list
        [backups]="backups"
        [loading]="backupsLoading"
        [error]="backupsError"
      />
    </main>
  `,
  styles: [`
    .shell {
      width: min(1120px, calc(100% - 2rem));
      margin: 0 auto;
      padding: 2rem 0 3rem;
    }

    header {
      display: flex;
      gap: 1rem;
      align-items: center;
      justify-content: space-between;
      padding-bottom: 1rem;
      border-bottom: 2px solid #17202a;
    }

    header p {
      margin: 0 0 0.25rem;
      color: #64748b;
      font-size: 0.8rem;
      font-weight: 800;
      text-transform: uppercase;
    }

    h1 {
      margin: 0;
      color: #17202a;
      font-size: clamp(1.6rem, 4vw, 2.4rem);
      line-height: 1.1;
    }

    button {
      min-width: 5.75rem;
      padding: 0.55rem 0.8rem;
      border: 1px solid #27313a;
      border-radius: 6px;
      color: #ffffff;
      background: #27313a;
      font-weight: 800;
      cursor: pointer;
    }

    button:disabled {
      border-color: #94a3b8;
      background: #94a3b8;
      cursor: wait;
    }

    .links {
      display: flex;
      flex-wrap: wrap;
      gap: 0.55rem;
      padding: 1rem 0 0.25rem;
    }

    .links a {
      display: inline-flex;
      align-items: center;
      min-height: 2.25rem;
      padding: 0.45rem 0.7rem;
      border: 1px solid #cbd5e1;
      border-radius: 6px;
      color: #17202a;
      background: #ffffff;
      font-size: 0.9rem;
      font-weight: 800;
      text-decoration: none;
    }

    .links a:hover {
      border-color: #1f6feb;
      color: #1f6feb;
    }

    @media (max-width: 640px) {
      header {
        align-items: flex-start;
        flex-direction: column;
      }
    }
  `]
})
export class AppComponent implements OnInit {
  health: ApiHealth | null = null;
  instances: Instance[] = [];
  backups: Backup[] = [];

  healthLoading = false;
  instancesLoading = false;
  backupsLoading = false;

  healthError = '';
  instancesError = '';
  backupsError = '';
  actionMessage = '';
  busyInstanceId = '';

  private readonly host = window.location.hostname || 'localhost';
  readonly serviceLinks = [
    { label: 'API', href: `http://${this.host}:5000/health` },
    { label: 'Prometheus', href: `http://${this.host}:9090` },
    { label: 'Grafana', href: `http://${this.host}:3000` },
    { label: 'Rundeck', href: `http://${this.host}:4440` },
    { label: 'Kibana', href: `http://${this.host}:5601` },
    { label: 'Elasticsearch', href: `http://${this.host}:9200` }
  ];

  constructor(
    private readonly healthService: HealthService,
    private readonly instancesService: InstancesService,
    private readonly backupsService: BackupsService
  ) {}

  get loadingAny(): boolean {
    return this.healthLoading || this.instancesLoading || this.backupsLoading;
  }

  ngOnInit(): void {
    this.loadAll();
  }

  loadAll(): void {
    this.loadHealth();
    this.loadInstances();
    this.loadBackups();
  }

  runBackup(instanceId: string): void {
    this.busyInstanceId = instanceId;
    this.actionMessage = `Starting backup for ${instanceId}...`;

    this.instancesService.triggerBackup(instanceId)
      .pipe(finalize(() => {
        this.busyInstanceId = '';
      }))
      .subscribe({
        next: (result) => {
          this.actionMessage = `${result.engine} backup for ${instanceId}: ${result.status}`;
          this.loadBackups();
        },
        error: (error: unknown) => {
          this.actionMessage = `Backup failed for ${instanceId}: ${this.errorMessage(error)}`;
        }
      });
  }

  private loadHealth(): void {
    this.healthLoading = true;
    this.healthError = '';

    this.healthService.getHealth()
      .pipe(finalize(() => {
        this.healthLoading = false;
      }))
      .subscribe({
        next: (health) => {
          this.health = health;
        },
        error: (error: unknown) => {
          this.health = null;
          this.healthError = this.errorMessage(error);
        }
      });
  }

  private loadInstances(): void {
    this.instancesLoading = true;
    this.instancesError = '';

    this.instancesService.listInstances()
      .pipe(finalize(() => {
        this.instancesLoading = false;
      }))
      .subscribe({
        next: (response) => {
          this.instances = response.instances;
        },
        error: (error: unknown) => {
          this.instances = [];
          this.instancesError = this.errorMessage(error);
        }
      });
  }

  private loadBackups(): void {
    this.backupsLoading = true;
    this.backupsError = '';

    this.backupsService.listBackups()
      .pipe(finalize(() => {
        this.backupsLoading = false;
      }))
      .subscribe({
        next: (response) => {
          this.backups = response.backups;
        },
        error: (error: unknown) => {
          this.backups = [];
          this.backupsError = this.errorMessage(error);
        }
      });
  }

  private errorMessage(error: unknown): string {
    if (typeof error === 'object' && error !== null && 'message' in error) {
      return String((error as { message: unknown }).message);
    }
    return 'Request failed';
  }
}
