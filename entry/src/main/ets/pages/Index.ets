import { Logger } from '../common/Logger';
import { DeskRecord, SAMPLE_RECORDS } from '../model/DeskRecord';
import { Clipboard, CopyFormat, PasteResult } from '../services/Clipboard';

const FORMATS: CopyFormat[] = [CopyFormat.Text, CopyFormat.Html, CopyFormat.Record];

@Entry
@Component
struct Index {
  @State selected: number = 0;
  @State records: DeskRecord[] = SAMPLE_RECORDS.slice();
  @State available: string = 'unknown';
  @State usedType: string = '';
  @State pasted: string = '';
  @State scratch: string = '';
  @State events: string[] = [];
  private clipboard: Clipboard = new Clipboard();
  private updates: number = 0;

  aboutToAppear(): void {
    this.clipboard.watch(() => {
      this.updates++;
      this.addEvent(`clipboard changed (#${this.updates})`);
      this.refreshTypes();
    });
    this.refreshTypes();
  }

  aboutToDisappear(): void {
    this.clipboard.unwatch();
  }

  addEvent(line: string): void {
    this.events = [line].concat(this.events).slice(0, 8);
    Logger.info('Index', line);
  }

  refreshTypes(): void {
    this.clipboard.availableTypes().then((types: string[]) => {
      this.available = types.length > 0 ? types.join(', ') : 'empty';
    });
  }

  copy(format: CopyFormat): void {
    const record: DeskRecord = this.records[this.selected];
    this.clipboard.copy(record, format).then((types: string[]) => {
      this.addEvent(`copied “${record.title}” as ${types.join(', ')}`);
    }).catch((error: Error) => this.addEvent(error.message));
  }

  paste(): void {
    this.clipboard.paste().then((result: PasteResult) => {
      if (result.usedType.length === 0) {
        this.usedType = 'nothing usable';
        this.pasted = '';
        this.addEvent(`paste: no supported type in ${result.types.join(', ') || 'clipboard'}`);
        return;
      }
      this.usedType = result.usedType;
      this.pasted = result.text;
      if (result.record !== undefined) {
        const copy: DeskRecord = new DeskRecord(this.records.length + 1, `${result.record.title} (pasted)`,
          result.record.owner, result.record.priority);
        this.records = this.records.concat([copy]);
      }
      this.addEvent(`pasted ${result.usedType} (offered: ${result.types.join(', ')})`);
    }).catch((error: Error) => this.addEvent(error.message));
  }

  @Builder
  heading(text: string) {
    Text(text)
      .fontSize(16)
      .fontWeight(FontWeight.Medium)
      .fontColor($r('app.color.text_primary'))
  }

  @Builder
  recordPanel() {
    Column({ space: 10 }) {
      this.heading('Records')
      List({ space: 6 }) {
        ForEach(this.records, (record: DeskRecord, index: number) => {
          ListItem() {
            Column({ space: 2 }) {
              Text(record.title)
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
              Text(`${record.owner} · ${record.priority}`)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
            }
            .width('100%')
            .padding(10)
            .borderRadius(8)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor(index === this.selected ? $r('app.color.row_selected') : $r('app.color.card_background'))
            .onClick(() => {
              this.selected = index;
            })
          }
        }, (record: DeskRecord) => `${record.id}`)
      }
      .layoutWeight(1)
      ForEach(FORMATS, (format: CopyFormat) => {
        Button(`Copy as ${format}`, { type: ButtonType.Normal })
          .width('100%')
          .borderRadius(8)
          .backgroundColor($r('app.color.accent'))
          .onClick(() => this.copy(format))
      }, (format: CopyFormat) => format)
    }
    .width(340)
    .height('100%')
  }

  @Builder
  pasteControls() {
    this.heading('Paste')
    Text(`On the clipboard: ${this.available}`)
      .fontSize(13)
      .fontColor($r('app.color.text_secondary'))
    PasteButton()
      .onClick((event: ClickEvent, result: PasteButtonOnClickResult) => {
        if (result === PasteButtonOnClickResult.SUCCESS) {
          this.paste();
        } else {
          this.addEvent('paste was not authorised');
        }
      })
    Text(this.usedType.length > 0 ? `Used: ${this.usedType}` : 'Nothing pasted yet')
      .fontSize(14)
      .fontColor($r('app.color.text_primary'))
    Text(this.pasted)
      .width('100%')
      .fontSize(13)
      .fontFamily('monospace')
      .fontColor($r('app.color.text_primary'))
  }

  @Builder
  pastePanel() {
    Column({ space: 10 }) {
      this.pasteControls()
      this.heading('Text field (Ctrl+C / Ctrl+V)')
      TextArea({ text: this.scratch, placeholder: 'Paste here with Ctrl+V or the context menu' })
        .id('scratch')
        .height(90)
        .onChange((value: string) => {
          this.scratch = value;
        })
      this.heading('Events')
      ForEach(this.events, (line: string, index: number) => {
        Text(line)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }, (line: string, index: number) => `${index}_${line}`)
    }
    .layoutWeight(1)
    .height('100%')
    .padding(16)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.card_background'))
  }

  build() {
    Row({ space: 16 }) {
      this.recordPanel()
      this.pastePanel()
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.page_background'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
