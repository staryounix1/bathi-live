export interface ZegoStorageConfig {
  vendor: number;
  region?: string;
  bucket?: string;
  accessKeyId?: string;
  accessKeySecret?: string;
  endpoint?: string;
}

export interface StartRecordOptions {
  roomId: string;
  clientTaskId: string;
  storage?: ZegoStorageConfig;
  width?: number;
  height?: number;
  fps?: number;
  bitrate?: number;
  outputFolder?: string;
}

function md5Bytes(bytes: Uint8Array): string {
  const shifts = [
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
  ];
  const K = new Uint32Array(64);
  for (let i = 0; i < 64; i++) {
    K[i] = Math.floor(Math.abs(Math.sin(i + 1)) * 4294967296) >>> 0;
  }
  const len = bytes.length;
  const bitLen = len * 8;
  const paddedLen = (((len + 8) >> 6) + 1) << 6;
  const msg = new Uint8Array(paddedLen);
  msg.set(bytes);
  msg[len] = 0x80;
  const view = new DataView(msg.buffer);
  view.setUint32(paddedLen - 8, bitLen >>> 0, true);
  view.setUint32(paddedLen - 4, Math.floor(bitLen / 4294967296) >>> 0, true);

  let a0 = 0x67452301;
  let b0 = 0xefcdab89;
  let c0 = 0x98badcfe;
  let d0 = 0x10325476;
  const M = new Uint32Array(16);
  for (let chunk = 0; chunk < paddedLen; chunk += 64) {
    for (let i = 0; i < 16; i++) {
      M[i] = view.getUint32(chunk + i * 4, true);
    }
    let A = a0;
    let B = b0;
    let C = c0;
    let D = d0;
    for (let i = 0; i < 64; i++) {
      let F: number;
      let g: number;
      if (i < 16) {
        F = (B & C) | (~B & D);
        g = i;
      } else if (i < 32) {
        F = (D & B) | (~D & C);
        g = (5 * i + 1) % 16;
      } else if (i < 48) {
        F = B ^ C ^ D;
        g = (3 * i + 5) % 16;
      } else {
        F = C ^ (B | ~D);
        g = (7 * i) % 16;
      }
      F = (F + A + K[i] + M[g]) >>> 0;
      A = D;
      D = C;
      C = B;
      const shifted = (F << shifts[i]) | (F >>> (32 - shifts[i]));
      B = (B + shifted) >>> 0;
    }
    a0 = (a0 + A) >>> 0;
    b0 = (b0 + B) >>> 0;
    c0 = (c0 + C) >>> 0;
    d0 = (d0 + D) >>> 0;
  }
  const out = new Uint8Array(16);
  const ov = new DataView(out.buffer);
  ov.setUint32(0, a0, true);
  ov.setUint32(4, b0, true);
  ov.setUint32(8, c0, true);
  ov.setUint32(12, d0, true);
  return Array.from(out)
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

export function md5(input: string): string {
  return md5Bytes(new TextEncoder().encode(input));
}

export function zegoSignature(
  appId: number | string,
  nonce: string,
  serverSecret: string,
  timestamp: number | string,
): string {
  return md5(`${appId}${nonce}${serverSecret}${timestamp}`);
}

export function signedRecordingUrl(args: {
  action: "StartRecord" | "StopRecord";
  appId: number | string;
  serverSecret: string;
  nonce: string;
  timestamp: number | string;
}): string {
  const signature = zegoSignature(
    args.appId,
    args.nonce,
    args.serverSecret,
    args.timestamp,
  );
  const params = new URLSearchParams({
    Action: args.action,
    AppId: String(args.appId),
    SignatureNonce: args.nonce,
    Timestamp: String(args.timestamp),
    SignatureVersion: "2.0",
    Signature: signature,
  });
  return `https://cloudrecord-api.zego.im/?${params.toString()}`;
}

export function randomNonce(): string {
  const bytes = new Uint8Array(8);
  crypto.getRandomValues(bytes);
  return Array.from(bytes)
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

export function buildStartRecordBody(options: StartRecordOptions) {
  const body: Record<string, unknown> = {
    RoomId: options.roomId,
    ClientTaskId: options.clientTaskId,
    RecordInputParams: {
      RecordMode: 2,
      StreamType: 3,
      MaxIdleTime: 60,
      MixConfig: {
        MixMode: 2,
        MixOutputStreamId: "mix",
        MixOutputVideoConfig: {
          Width: options.width ?? 720,
          Height: options.height ?? 1280,
          Fps: options.fps ?? 15,
          Bitrate: options.bitrate ?? 1000000,
        },
      },
    },
    RecordOutputParams: {
      OutputFileFormat: "mp4",
      OutputFolder: options.outputFolder ?? "bathi/",
    },
  };
  const s = options.storage;
  if (s && s.vendor > 0) {
    const storage: Record<string, unknown> = { Vendor: s.vendor };
    if (s.region) storage.Region = s.region;
    if (s.bucket) storage.Bucket = s.bucket;
    if (s.accessKeyId) storage.AccessKeyId = s.accessKeyId;
    if (s.accessKeySecret) storage.AccessKeySecret = s.accessKeySecret;
    if (s.endpoint) storage.EndPoint = s.endpoint;
    body.StorageParams = storage;
  }
  return body;
}

export function buildStopRecordBody(taskId: string) {
  return { TaskId: taskId };
}
