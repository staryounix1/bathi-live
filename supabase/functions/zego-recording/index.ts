import {
  buildStartRecordBody,
  buildStopRecordBody,
  randomNonce,
  signedRecordingUrl,
  type ZegoStorageConfig,
} from "./zego.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-app-key",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
};

function json(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function env(name: string): string {
  return (Deno.env.get(name) ?? "").trim();
}

function storageFromEnv(): ZegoStorageConfig | undefined {
  const vendor = Number(env("ZEGO_STORAGE_VENDOR") || "0");
  if (!vendor) return undefined;
  return {
    vendor,
    region: env("ZEGO_STORAGE_REGION") || undefined,
    bucket: env("ZEGO_STORAGE_BUCKET") || undefined,
    accessKeyId: env("ZEGO_STORAGE_ACCESS_KEY_ID") || undefined,
    accessKeySecret: env("ZEGO_STORAGE_ACCESS_KEY_SECRET") || undefined,
    endpoint: env("ZEGO_STORAGE_ENDPOINT") || undefined,
  };
}

async function callZego(
  action: "StartRecord" | "StopRecord",
  body: unknown,
  appId: number,
  serverSecret: string,
): Promise<{ status: number; data: Record<string, unknown> }> {
  const url = signedRecordingUrl({
    action,
    appId,
    serverSecret,
    nonce: randomNonce(),
    timestamp: Math.floor(Date.now() / 1000),
  });
  const response = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  let data: Record<string, unknown> = {};
  const text = await response.text();
  try {
    data = JSON.parse(text);
  } catch {
    data = { Code: -1, Message: text.slice(0, 300) };
  }
  return { status: response.status, data };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method === "GET") {
    return json({ ok: true, service: "zego-recording" });
  }
  if (req.method !== "POST") {
    return json({ ok: false, error: "method_not_allowed" }, 405);
  }

  const appKey = env("BATHI_RECORDING_KEY");
  if (!appKey) {
    return json({ ok: false, error: "recording_key_missing" }, 500);
  }
  if (req.headers.get("x-app-key") !== appKey) {
    return json({ ok: false, error: "unauthorized" }, 401);
  }

  const appId = Number(env("ZEGO_APP_ID") || "1662006448");
  const serverSecret = env("ZEGO_SERVER_SECRET");
  if (!serverSecret) {
    return json({ ok: false, error: "ZEGO_SERVER_SECRET_missing" }, 500);
  }

  let payload: Record<string, unknown>;
  try {
    payload = await req.json();
  } catch {
    return json({ ok: false, error: "invalid_json" }, 400);
  }

  const action = String(payload.action ?? "");
  try {
    if (action === "start") {
      const roomId = String(payload.roomId ?? "").trim();
      if (!roomId) return json({ ok: false, error: "roomId_required" }, 400);
      const clientTaskId =
        String(payload.clientTaskId ?? "").trim() ||
        `bathi_${roomId}_${Date.now()}`.slice(0, 128);
      const body = buildStartRecordBody({
        roomId,
        clientTaskId,
        storage: storageFromEnv(),
        width: Number(payload.width ?? 720) || 720,
        height: Number(payload.height ?? 1280) || 1280,
      });
      const result = await callZego("StartRecord", body, appId, serverSecret);
      return json(
        {
          ok: result.status >= 200 && result.status < 300 && result.data.Code === 0,
          action: "start",
          code: result.data.Code ?? result.status,
          message: result.data.Message ?? "",
          taskId: result.data.Data
            ? (result.data.Data as Record<string, unknown>).TaskId ??
              result.data.TaskId
            : result.data.TaskId,
        },
        result.status >= 200 && result.status < 300 ? 200 : 502,
      );
    }
    if (action === "stop") {
      const taskId = String(payload.taskId ?? "").trim();
      if (!taskId) return json({ ok: false, error: "taskId_required" }, 400);
      const result = await callZego(
        "StopRecord",
        buildStopRecordBody(taskId),
        appId,
        serverSecret,
      );
      return json(
        {
          ok: result.status >= 200 && result.status < 300 && result.data.Code === 0,
          action: "stop",
          code: result.data.Code ?? result.status,
          message: result.data.Message ?? "",
        },
        result.status >= 200 && result.status < 300 ? 200 : 502,
      );
    }
    return json({ ok: false, error: "unknown_action" }, 400);
  } catch (error) {
    return json({ ok: false, error: String(error) }, 502);
  }
});
