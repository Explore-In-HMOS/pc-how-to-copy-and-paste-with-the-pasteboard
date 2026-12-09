import { util } from '@kit.ArkTS';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { Logger } from '../common/Logger';
import { DeskRecord, RECORD_MIME, recordFromJson } from '../model/DeskRecord';

export enum CopyFormat {
  Text = 'Plain text',
  Html = 'HTML + plain text',
  Record = 'Record + HTML + plain text'
}

export class PasteResult {
  types: string[] = [];
  usedType: string = '';
  text: string = '';
  record: DeskRecord | undefined = undefined;
}

const PREFERRED: string[] = [RECORD_MIME, pasteboard.MIMETYPE_TEXT_HTML, pasteboard.MIMETYPE_TEXT_PLAIN];

export class Clipboard {
  private board: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
  private listener: () => void = () => {};

  watch(onUpdate: () => void): void {
    this.listener = onUpdate;
    try {
      this.board.on('update', this.listener);
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.warn('Clipboard', `watch failed: ${err.code}`);
    }
  }

  unwatch(): void {
    try {
      this.board.off('update', this.listener);
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.warn('Clipboard', `unwatch failed: ${err.code}`);
    }
  }

  async copy(record: DeskRecord, format: CopyFormat): Promise<string[]> {
    const entries: Record<string, pasteboard.ValueType> = {};
    entries[pasteboard.MIMETYPE_TEXT_PLAIN] = record.asText();
    if (format !== CopyFormat.Text) {
      entries[pasteboard.MIMETYPE_TEXT_HTML] = record.asHtml();
    }
    if (format === CopyFormat.Record) {
      entries[RECORD_MIME] = this.encode(record.asJson());
    }
    try {
      await this.board.setData(pasteboard.createData(entries));
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      throw new Error(`copy failed: ${err.code} ${err.message}`);
    }
    return Object.keys(entries);
  }

  async availableTypes(): Promise<string[]> {
    try {
      return await this.board.getMimeTypes();
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.warn('Clipboard', `getMimeTypes failed: ${err.code} ${err.message}`);
      return [];
    }
  }

  async paste(): Promise<PasteResult> {
    const result: PasteResult = new PasteResult();
    try {
      const data: pasteboard.PasteData = await this.board.getData();
      if (data.getRecordCount() === 0) {
        return result;
      }
      const record: pasteboard.PasteDataRecord = data.getRecord(0);
      result.types = record.getValidTypes(PREFERRED);
      for (const type of PREFERRED) {
        if (!result.types.includes(type)) {
          continue;
        }
        const raw: pasteboard.ValueType = await record.getData(type);
        const value: string = type === RECORD_MIME ? this.decode(raw as ArrayBuffer) : raw as string;
        if (type === RECORD_MIME) {
          result.record = recordFromJson(value);
          if (result.record === undefined) {
            continue;
          }
        }
        result.usedType = type;
        result.text = value;
        break;
      }
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      throw new Error(`paste failed: ${err.code} ${err.message}`);
    }
    return result;
  }

  private encode(text: string): ArrayBuffer {
    const bytes: Uint8Array = new util.TextEncoder().encodeInto(text);
    return bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength) as ArrayBuffer;
  }

  private decode(buffer: ArrayBuffer): string {
    return util.TextDecoder.create('utf-8').decodeToString(new Uint8Array(buffer));
  }
}
