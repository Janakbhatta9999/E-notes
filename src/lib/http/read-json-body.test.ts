import { describe, expect, it, vi } from "vitest";
import { readJsonBody } from "./read-json-body";

function streamRequest(chunks: Uint8Array[], cancel?: () => void) {
  const body = new ReadableStream<Uint8Array>({
    pull(controller) {
      const chunk = chunks.shift();
      if (chunk) controller.enqueue(chunk);
      else controller.close();
    },
    cancel,
  });
  return new Request("http://localhost/api/report-issue", { method: "POST", body, duplex: "half" } as RequestInit);
}

describe(readJsonBody, () => {
  it("cancels an oversized stream without a declared content length", async () => {
    const cancel = vi.fn();
    const request = streamRequest([new Uint8Array(8), new Uint8Array(8), new Uint8Array(8)], cancel);
    expect(await readJsonBody(request, 12)).toEqual({ ok: false, status: 413 });
    expect(cancel).toHaveBeenCalledOnce();
  });

  it("preserves UTF-8 characters split across chunks", async () => {
    const payload = { details: "पाठ" };
    const encoded = new TextEncoder().encode(JSON.stringify(payload));
    const request = streamRequest([...encoded].map((byte) => Uint8Array.of(byte)));
    expect(await readJsonBody(request, encoded.length)).toEqual({ ok: true, data: payload });
  });

  it("rejects malformed JSON", async () => {
    const request = new Request("http://localhost/api/report-issue", { method: "POST", body: "{" });
    expect(await readJsonBody(request, 100)).toEqual({ ok: false, status: 400 });
  });
});
