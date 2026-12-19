import assert from "node:assert/strict";
import { test } from "node:test";
import {
  buildStartRecordBody,
  buildStopRecordBody,
  md5,
  signedRecordingUrl,
  zegoSignature,
} from "./zego.ts";

test("md5 matches known vectors", () => {
  assert.equal(md5(""), "d41d8cd98f00b204e9800998ecf8427e");
  assert.equal(md5("abc"), "900150983cd24fb0d6963f7d28e17f72");
  assert.equal(
    md5("The quick brown fox jumps over the lazy dog"),
    "9e107d9d372bb6826bd81d3542a419d6",
  );
});

test("zego signature = md5(AppId + nonce + secret + timestamp)", () => {
  assert.equal(
    zegoSignature(1234567890, "abcdef0123456789", "secret", 1700000000),
    md5("1234567890abcdef0123456789secret1700000000"),
  );
});

test("signed url includes required query params", () => {
  const url = new URL(
    signedRecordingUrl({
      action: "StartRecord",
      appId: 1662006448,
      serverSecret: "s3cr3t",
      nonce: "0123456789abcdef",
      timestamp: 1700000000,
    }),
  );
  assert.equal(url.origin + url.pathname, "https://cloudrecord-api.zego.im/");
  assert.equal(url.searchParams.get("Action"), "StartRecord");
  assert.equal(url.searchParams.get("AppId"), "1662006448");
  assert.equal(url.searchParams.get("SignatureVersion"), "2.0");
  assert.equal(url.searchParams.get("SignatureNonce"), "0123456789abcdef");
  assert.equal(url.searchParams.get("Timestamp"), "1700000000");
  assert.equal(
    url.searchParams.get("Signature"),
    md5("16620064480123456789abcdefs3cr3t1700000000"),
  );
});

test("start body requests mixed stream mp4 with optional storage", () => {
  const body = buildStartRecordBody({
    roomId: "room1",
    clientTaskId: "task1",
    storage: {
      vendor: 2,
      region: "oss-cn",
      bucket: "b",
      accessKeyId: "id",
      accessKeySecret: "key",
    },
  });
  assert.equal(body.RoomId, "room1");
  assert.equal(body.ClientTaskId, "task1");
  const input = body.RecordInputParams as Record<string, any>;
  assert.equal(input.RecordMode, 2);
  assert.equal(input.StreamType, 3);
  assert.equal(input.MixConfig.MixOutputVideoConfig.Width, 720);
  assert.equal(input.MixConfig.MixOutputVideoConfig.Height, 1280);
  assert.equal((body.RecordOutputParams as any).OutputFileFormat, "mp4");
  assert.equal((body.StorageParams as any).Bucket, "b");

  const noStorage = buildStartRecordBody({ roomId: "r", clientTaskId: "t" });
  assert.equal("StorageParams" in noStorage, false);
  assert.deepEqual(buildStopRecordBody("task1"), { TaskId: "task1" });
});
