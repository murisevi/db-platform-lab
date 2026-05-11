import { Component, Input } from '@angular/core';

import { Backup } from '../../models';
import { StatusBadgeComponent } from '../status-badge/status-badge.component';

@Component({
  selector: 'dblab-backup-list',
  standalone: true,
  imports: [StatusBadgeComponent],
  template: `
    <section class="section">
      <h2>Backups</h2>

      @if (loading) {
        <p class="muted">Loading backups...</p>
      } @else if (error) {
        <p class="error">{{ error }}</p>
      } @else if (backups.length === 0) {
        <p class="muted">No backup metadata found yet.</p>
      } @else {
        <div class="backup-grid">
          @for (backup of backups; track backup.metadata_file || backup.backup_file || backup.created_at) {
            <article>
              <div>
                <h3>{{ backup.engine || 'unknown engine' }}</h3>
                <dblab-status-badge [label]="backup.status || 'unknown'" />
              </div>
              <dl>
                <dt>Database</dt>
                <dd>{{ backup.database || backup.bucket || 'not reported' }}</dd>
                <dt>Created</dt>
                <dd>{{ backup.created_at || 'not reported' }}</dd>
                <dt>File</dt>
                <dd>{{ backup.backup_file || backup.metadata_file || 'not reported' }}</dd>
              </dl>
            </article>
          }
        </div>
      }
    </section>
  `,
  styles: [`
    .section {
      padding: 1.25rem 0;
    }

    h2 {
      margin: 0 0 0.75rem;
      color: #17202a;
      font-size: 1.15rem;
    }

    .backup-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(16rem, 1fr));
      gap: 0.9rem;
    }

    article {
      padding: 1rem;
      border: 1px solid #d8dee4;
      border-radius: 8px;
      background: #ffffff;
    }

    article > div {
      display: flex;
      gap: 0.75rem;
      align-items: center;
      justify-content: space-between;
      margin-bottom: 0.75rem;
    }

    h3 {
      margin: 0;
      color: #17202a;
      font-size: 1rem;
    }

    dl {
      display: grid;
      grid-template-columns: 5rem minmax(0, 1fr);
      gap: 0.45rem 0.75rem;
      margin: 0;
    }

    dt {
      color: #64748b;
      font-weight: 700;
    }

    dd {
      min-width: 0;
      margin: 0;
      overflow-wrap: anywhere;
      color: #27313a;
    }

    .muted {
      color: #64748b;
    }

    .error {
      color: #991b1b;
      font-weight: 600;
    }
  `]
})
export class BackupListComponent {
  @Input() backups: Backup[] = [];
  @Input() loading = false;
  @Input() error = '';
}
