import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';

import { ApiHealth } from '../models';
import { apiUrl } from './api-url';

@Injectable({ providedIn: 'root' })
export class HealthService {
  constructor(private readonly http: HttpClient) {}

  getHealth(): Observable<ApiHealth> {
    return this.http.get<ApiHealth>(apiUrl('/health'));
  }
}
