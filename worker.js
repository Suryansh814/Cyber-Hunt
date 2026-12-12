const CORS_HEADERS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type"
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { "Content-Type": "application/json", ...CORS_HEADERS }
  });
}

async function hmacSha256Hex(secret, message) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    enc.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(message));
  return [...new Uint8Array(sig)].map(b => b.toString(16).padStart(2, "0")).join("");
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    if (request.method !== "POST") {
      return json({ error: "Method not allowed" }, 405);
    }

    const url = new URL(request.url);
    const body = await request.json().catch(() => ({}));

    if (url.pathname === "/create-order") {
      const amount = Number(body.amount || 499) * 100;
      const auth = btoa(`${env.RAZORPAY_KEY_ID}:${env.RAZORPAY_KEY_SECRET}`);
      const res = await fetch("https://api.razorpay.com/v1/orders", {
        method: "POST",
        headers: {
          "Authorization": `Basic ${auth}`,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          amount,
          currency: "INR",
          receipt: `ch_${Date.now()}`,
          notes: { courseId: body.courseId || "", email: body.email || "" }
        })
      });
      const order = await res.json();
      if (!res.ok) return json({ error: order?.error?.description || "Order creation failed" }, 400);
      return json({ orderId: order.id, amount: order.amount, currency: order.currency });
    }

    if (url.pathname === "/verify-payment") {
      const { razorpay_order_id, razorpay_payment_id, razorpay_signature } = body;
      if (!razorpay_order_id || !razorpay_payment_id || !razorpay_signature) {
        return json({ verified: false, error: "Missing payment fields" }, 400);
      }
      const expected = await hmacSha256Hex(
        env.RAZORPAY_KEY_SECRET,
        `${razorpay_order_id}|${razorpay_payment_id}`
      );
      const verified = expected === razorpay_signature;
      return json({ verified, paymentId: razorpay_payment_id }, verified ? 200 : 400);
    }

    return json({ error: "Not found" }, 404);
  }
};
