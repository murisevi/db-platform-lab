import { Component, Input } from '@angular/core';

@Component({
  selector: 'dblab-status-badge',
  standalone: true,
  template: '<span [class]="badgeClass">{{ label }}</span>',
  styles: [`
    .badge {
      display: inline-flex;
      align-items: center;
      min-height: 1.5rem;
      padding: 0.2rem 0.55rem;
      border-radius: 999px;
      border: 1px solid #b8c2cc;
      color: #27313a;
      background: #f4f7f9;
      font-size: 0.78rem;
      font-weight: 700;
      text-transform: uppercase;
    }

    .healthy,
    .ok,
    .success,
    .running {
      color: #14532d;
      background: #dcfce7;
      border-color: #86efac;
    }

    .starting,
    .unknown,
    .warning {
      color: #713f12;
      background: #fef3c7;
      border-color: #facc15;
    }

    .unhealthy,
    .error,
    .failed,
    .down,
    .exited {
      color: #7f1d1d;
      background: #fee2e2;
      border-color: #fca5a5;
    }
  `]
})
export class StatusBadgeComponent {
  @Input({ required: true }) label = 'unknown';

  get tone(): string {
    return this.label.toLowerCase().replace(/\s+/g, '-');
  }

  get badgeClass(): string {
    return `badge ${this.tone}`;
  }
}
