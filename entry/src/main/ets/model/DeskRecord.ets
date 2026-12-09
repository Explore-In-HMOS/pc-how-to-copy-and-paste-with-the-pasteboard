export const RECORD_MIME: string = 'application/x-desk-record+json';

export class DeskRecord {
  id: number;
  title: string;
  owner: string;
  priority: string;

  constructor(id: number, title: string, owner: string, priority: string) {
    this.id = id;
    this.title = title;
    this.owner = owner;
    this.priority = priority;
  }

  asText(): string {
    return `${this.title} (owner ${this.owner}, priority ${this.priority})`;
  }

  asHtml(): string {
    return `<table><tr><th>Title</th><th>Owner</th><th>Priority</th></tr><tr><td>${escapeHtml(this.title)}</td>` +
      `<td>${escapeHtml(this.owner)}</td><td>${escapeHtml(this.priority)}</td></tr></table>`;
  }

  asJson(): string {
    return JSON.stringify(this);
  }
}

interface DeskRecordJson {
  id: number;
  title: string;
  owner: string;
  priority: string;
}

export function escapeHtml(value: string): string {
  return value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

export function recordFromJson(text: string): DeskRecord | undefined {
  try {
    const value: DeskRecordJson = JSON.parse(text) as DeskRecordJson;
    if (typeof value.id !== 'number' || typeof value.title !== 'string') {
      return undefined;
    }
    return new DeskRecord(value.id, value.title, value.owner ?? '', value.priority ?? '');
  } catch (error) {
    return undefined;
  }
}

export const SAMPLE_RECORDS: DeskRecord[] = [
  new DeskRecord(1, 'Replace docking station', 'Selin', 'High'),
  new DeskRecord(2, 'Install DevEco Studio <6.1>', 'Mert', 'Normal'),
  new DeskRecord(3, 'Grant VPN access & tokens', 'Ece', 'Low')
];
