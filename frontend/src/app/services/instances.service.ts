import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';

import { BackupActionResult, Instance } from '../models';
import { apiUrl } from './api-url';

interface InstancesResponse {
  instances: Instance[];
}

@Injectable({ providedIn: 'root' })
export class InstancesService {
  constructor(private readonly http: HttpClient) {}

  listInstances(): Observable<InstancesResponse> {
    return this.http.get<InstancesResponse>(apiUrl('/api/instances'));
  }

  triggerBackup(instanceId: string): Observable<BackupActionResult> {
    return this.http.post<BackupActionResult>(apiUrl(`/api/instances/${instanceId}/backup`), {});
  }
}
