import { ImageResponse } from "next/og";

export const alt = "eNotes Nepal";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function OgImage() {
  return new ImageResponse(
    (
      <div style={{ fontSize: 64, background: "#0f172a", color: "white", width: "100%", height: "100%", display: "flex", alignItems: "center", justifyContent: "center" }}>
        eNotes Nepal
      </div>
    ),
    { ...size },
  );
}