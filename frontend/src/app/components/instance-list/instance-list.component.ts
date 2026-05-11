import { Component, EventEmitter, Input, Output } from '@angular/core';

import { Instance } from '../../models';
import { StatusBadgeComponent } from '../status-badge/status-badge.component';

@Component({
  selector: 'dblab-instance-list',
  standalone: true,
  imports: [StatusBadgeComponent],
  template: `
    <section class="section">
      <div class="section-title">
        <h2>Instances</h2>
        @if (actionMessage) {
          <p class="action-message">{{ actionMessage }}</p>
        }
      </div>

      @if (loading) {
        <p class="muted">Loading instances...</p>
      } @else if (error) {
        <p class="error">{{ error }}</p>
      } @else if (instances.length === 0) {
        <p class="muted">No running database instances returned by the API.</p>
      } @else {
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Instance</th>
                <th>Engine</th>
                <th>Role</th>
                <th>Status</th>
                <th>Health</th>
                <th>Last backup</th>
                <th>Action</th>
              </tr>
            </thead>
            <tbody>
              @for (instance of instances; track instance.instance_id) {
                <tr>
                  <td>{{ instance.instance_id }}</td>
                  <td>{{ instance.engine }}</td>
                  <td>{{ instance.role }}</td>
                  <td><dblab-status-badge [label]="instance.status" /></td>
                  <td><dblab-status-badge [label]="instance.health" /></td>
                  <td>{{ instance.last_backup_at || 'not reported' }}</td>
                  <td>
                    <button type="button" [disabled]="busyInstanceId === instance.instance_id" (click)="backup.emit(instance.instance_id)">
                      {{ busyInstanceId === instance.instance_id ? 'Running...' : 'Backup' }}
                    </button>
                  </td>
                </tr>
              }
            </tbody>
          </table>
        </div>
      }
    </section>
  `,
  styles: [`
    .section {
      padding: 1.25rem 0;
    }

    .section-title {
      display: flex;
      gap: 1rem;
      align-items: baseline;
      justify-content: space-between;
      margin-bottom: 0.75rem;
    }

    h2 {
      margin: 0;
      color: #17202a;
      font-size: 1.15rem;
    }

    .table-wrap {
      overflow-x: auto;
      border: 1px solid #d8dee4;
      border-radius: 8px;
      background: #ffffff;
    }

    table {
      width: 100%;
      min-width: 780px;
      border-collapse: collapse;
    }

    th,
    td {
      padding: 0.8rem 0.9rem;
      border-bottom: 1px solid #e5e7eb;
      text-align: left;
      vertical-align: middle;
      color: #27313a;
    }

    th {
      background: #f7f9fb;
      color: #475569;
      font-size: 0.78rem;
      text-transform: uppercase;
    }

    tr:last-child td {
      border-bottom: 0;
    }

    button {
      min-width: 5.5rem;
      padding: 0.45rem 0.75rem;
      border: 1px solid #1f6feb;
      border-radius: 6px;
      color: #ffffff;
      background: #1f6feb;
      font-weight: 700;
      cursor: pointer;
    }

    button:disabled {
      border-color: #94a3b8;
      background: #94a3b8;
      cursor: wait;
    }

    .muted {
      color: #64748b;
    }

    .error {
      color: #991b1b;
      font-weight: 600;
    }

    .action-message {
      margin: 0;
      color: #334155;
      font-size: 0.9rem;
    }
  `]
})
export class InstanceListComponent {
  @Input() instances: Instance[] = [];
  @Input() loading = false;
  @Input() error = '';
  @Input() busyInstanceId = '';
  @Input() actionMessage = '';
  @Output() backup = new EventEmitter<string>();
}
