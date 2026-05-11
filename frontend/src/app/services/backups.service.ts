import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';

import { Backup } from '../models';
import { apiUrl } from './api-url';

interface BackupsResponse {
  backups: Backup[];
}

@Injectable({ providedIn: 'root' })
export class BackupsService {
  constructor(private readonly http: HttpClient) {}

  listBackups(): Observable<BackupsResponse> {
    return this.http.get<BackupsResponse>(apiUrl('/api/backups'));
  }
}
