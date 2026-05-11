import { Component, Input } from '@angular/core';

import { ApiHealth, Instance } from '../../models';
import { StatusBadgeComponent } from '../status-badge/status-badge.component';

@Component({
  selector: 'dblab-health-summary',
  standalone: true,
  imports: [StatusBadgeComponent],
  template: `
    <section class="panel">
      <div>
        <h2>Health</h2>
        @if (loading) {
          <p class="muted">Loading API health...</p>
        } @else if (error) {
          <p class="error">{{ error }}</p>
        } @else if (health) {
          <div class="health-line">
            <span>{{ health.service }}</span>
            <dblab-status-badge [label]="health.status" />
          </div>
        }
      </div>

      <div class="metrics">
        <div>
          <strong>{{ healthyCount }}</strong>
          <span>Healthy</span>
        </div>
        <div>
          <strong>{{ degradedCount }}</strong>
          <span>Degraded</span>
        </div>
        <div>
          <strong>{{ downCount }}</strong>
          <span>Down</span>
        </div>
      </div>
    </section>
  `,
  styles: [`
    .panel {
      display: grid;
      grid-template-columns: minmax(0, 1fr) auto;
      gap: 1rem;
      align-items: center;
      padding: 1rem 0;
      border-bottom: 1px solid #d8dee4;
    }

    h2 {
      margin: 0 0 0.5rem;
      color: #17202a;
      font-size: 1.15rem;
    }

    .health-line {
      display: flex;
      gap: 0.75rem;
      align-items: center;
      color: #334155;
      font-weight: 600;
    }

    .metrics {
      display: grid;
      grid-template-columns: repeat(3, minmax(5rem, 1fr));
      gap: 0.75rem;
    }

    .metrics div {
      padding: 0.75rem;
      border: 1px solid #d8dee4;
      border-radius: 8px;
      background: #ffffff;
    }

    strong,
    span {
      display: block;
    }

    strong {
      color: #17202a;
      font-size: 1.35rem;
    }

    .muted {
      color: #64748b;
    }

    .error {
      color: #991b1b;
      font-weight: 600;
    }

    @media (max-width: 720px) {
      .panel {
        grid-template-columns: 1fr;
      }
    }
  `]
})
export class HealthSummaryComponent {
  @Input() health: ApiHealth | null = null;
  @Input() instances: Instance[] = [];
  @Input() loading = false;
  @Input() error = '';

  get healthyCount(): number {
    return this.instances.filter((item) => item.health.toLowerCase() === 'healthy').length;
  }

  get degradedCount(): number {
    return this.instances.filter((item) => {
      const health = item.health.toLowerCase();
      return health !== 'healthy' && health !== 'unhealthy';
    }).length;
  }

  get downCount(): number {
    return this.instances.filter((item) => item.health.toLowerCase() === 'unhealthy').length;
  }
}
