"use client";

import { useState, type FormEvent } from "react";
import type { Locale } from "@/i18n";
import { messages as translations } from "@/i18n";

type Source = {
  title: string;
  href: string;
  language: "en" | "ne";
};

type ChatMessage = {
  role: "user" | "assistant";
  content: string;
  sources?: Source[];
};

type StreamChunk = {
  error?: unknown;
  choices?: Array<{
    delta?: {
      content?: string;
    };
  }>;
};

function isSource(value: unknown): value is Source {
  if (typeof value !== "object" || value === null) return false;
  const source = value as Record<string, unknown>;
  return (
    typeof source.title === "string" &&
    typeof source.href === "string" &&
    (source.language === "en" || source.language === "ne")
  );
}

export function AssistantChat({ locale }: { locale: Locale }) {
  const t = translations[locale];
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState("");
  const [pending, setPending] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const question = input.trim();
    if (!question || pending) return;

    const userMessage: ChatMessage = { role: "user", content: question };
    const conversation = [...messages, userMessage].slice(-8);
    setMessages((current) => [...current, userMessage, { role: "assistant", content: "", sources: [] }]);
    setInput("");
    setPending(true);

    try {
      const response = await fetch("/api/ai-tutor", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ locale, messages: conversation }),
      });

      if (!response.ok) {
        throw new Error(t.aiTutorError);
      }
      if (!response.body) {
        throw new Error(t.aiTutorError);
      }

      const reader = response.body.getReader();
      const decoder = new TextDecoder();
      let buffer = "";
      let streamedText = "";

      function updateAssistant(update: (message: ChatMessage) => ChatMessage) {
        setMessages((current) => {
          const next = [...current];
          const last = next[next.length - 1];
          if (last?.role === "assistant") next[next.length - 1] = update(last);
          return next;
        });
      }

      function processFrame(frame: string) {
        const lines = frame.split("\n");
        const eventName = lines.find((line) => line.startsWith("event:"))?.slice(6).trim();
        const data = lines.filter((line) => line.startsWith("data:")).map((line) => line.slice(5).trim()).join("\n");
        if (!data) return;

        if (eventName === "sources") {
          const sources: unknown = JSON.parse(data);
          if (!Array.isArray(sources) || !sources.every(isSource)) throw new Error(t.aiTutorError);
          updateAssistant((message) => ({ ...message, sources }));
          return;
        }
        if (eventName === "error") throw new Error(t.aiTutorError);
        if (data === "[DONE]") return;

        const chunk = JSON.parse(data) as StreamChunk;
        if (chunk.error) throw new Error(t.aiTutorError);
        const text = chunk.choices?.[0]?.delta?.content;
        if (text) {
          streamedText += text;
          updateAssistant((message) => ({ ...message, content: message.content + text }));
        }
      }

      while (true) {
        const { done, value } = await reader.read();
        buffer += decoder.decode(value, { stream: !done }).replace(/\r\n/g, "\n");
        let boundary = buffer.indexOf("\n\n");
        while (boundary >= 0) {
          const frame = buffer.slice(0, boundary);
          buffer = buffer.slice(boundary + 2);
          processFrame(frame);
          boundary = buffer.indexOf("\n\n");
        }
        if (done) break;
      }
      if (buffer.trim()) processFrame(buffer);
      if (!streamedText) {
        updateAssistant((message) => ({ ...message, content: t.aiTutorError }));
      }
    } catch (error) {
      const message = error instanceof Error ? error.message : t.aiTutorError;
      setMessages((current) => {
        const next = [...current];
        const last = next[next.length - 1];
        if (last?.role === "assistant") {
          next[next.length - 1] = { ...last, content: last.content || message };
        }
        return next;
      });
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="mx-auto max-w-3xl overflow-hidden rounded-2xl border border-border bg-white shadow-sm">
      <div className="min-h-72 space-y-5 p-5 sm:p-7" aria-live="polite">
        {messages.length === 0 && (
          <div className="rounded-2xl bg-page-bg p-5 text-sm leading-7 text-text">
            {t.aiTutorGreeting}
          </div>
        )}
        {messages.map((message, index) => (
          <article
            key={`${index}-${message.role}`}
            className={`rounded-2xl p-4 text-sm leading-7 ${
              message.role === "user"
                ? "ml-8 bg-science text-white sm:ml-16"
                : "mr-4 bg-page-bg text-text sm:mr-10"
            }`}
          >
            {message.role === "assistant" && pending && index === messages.length - 1 && !message.content
              ? t.aiTutorThinking
              : message.content}
            {message.sources && message.sources.length > 0 && (
              <div className="mt-4 border-t border-border pt-3">
                <p className="mb-1 text-xs font-bold uppercase tracking-wide text-muted">{t.aiTutorSources}</p>
                <ul className="space-y-1">
                  {message.sources.map((source, sourceIndex) => (
                    <li key={`${source.href}-${sourceIndex}`}>
                      <a
                        href={source.href}
                        className="font-semibold text-science underline decoration-science/40 underline-offset-2 hover:text-science-dark"
                      >
                        [{sourceIndex + 1}] {source.title} · {source.language === "ne" ? t.nepali : t.english}
                      </a>
                    </li>
                  ))}
                </ul>
              </div>
            )}
          </article>
        ))}
      </div>

      <form onSubmit={submit} className="flex items-end gap-3 border-t border-border p-4 sm:p-5">
        <label htmlFor="ai-tutor-question" className="sr-only">{t.aiTutorPlaceholder}</label>
        <textarea
          id="ai-tutor-question"
          value={input}
          onChange={(event) => setInput(event.target.value)}
          maxLength={1200}
          rows={2}
          placeholder={t.aiTutorPlaceholder}
          disabled={pending}
          className="min-h-12 min-w-0 flex-1 resize-y rounded-xl border border-border px-4 py-3 text-sm text-text placeholder:text-muted disabled:bg-page-bg"
        />
        <button
          type="submit"
          disabled={pending || !input.trim()}
          className="h-12 shrink-0 rounded-xl bg-science px-5 text-sm font-bold text-white transition-colors hover:bg-science-dark disabled:cursor-not-allowed disabled:opacity-50"
        >
          {t.aiTutorSend}
        </button>
      </form>
      <p className="border-t border-border px-4 py-3 text-xs leading-5 text-muted sm:px-5">
        {t.aiTutorPrivacyNotice}
      </p>
    </div>
  );
}
