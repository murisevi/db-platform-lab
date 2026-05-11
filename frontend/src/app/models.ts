export interface ApiHealth {
  status: string;
  service: string;
}

export interface Instance {
  instance_id: string;
  engine: string;
  role: string;
  status: string;
  health: string;
  last_backup_at?: string;
}

export interface Backup {
  engine?: string;
  database?: string;
  bucket?: string;
  created_at?: string;
  status?: string;
  backup_file?: string;
  metadata_file?: string;
}

export interface BackupActionResult {
  status: string;
  instance_id: string;
  engine: string;
  stdout: string;
  stderr: string;
}
