import { StreamClient } from '@stream-io/node-sdk';

const apiKey = process.env.STREAM_API_KEY;
const secret = process.env.STREAM_API_SECRET;
if (!apiKey || !secret) throw new Error('Set STREAM_API_KEY and STREAM_API_SECRET env vars');
const client = new StreamClient(apiKey, secret);

async function checkCall() {
  const channelId = "uQXhGmjUUAVjcyZDUxP8uE44tHx2-sGzfSmytI6Na00nMPPAeSbPCxgi1";
  const uniqueCallId = `${channelId}-video-${Date.now()}`.replace(/[^a-zA-Z0-9-]/g, '');

  console.log("TESTING Call ID:", uniqueCallId);
  try {
    const call = client.video.call("default", uniqueCallId);
    await call.getOrCreate({
      data: {
        created_by_id: '123'
      }
    });
    console.log("SUCCESS creating call with ID length:", uniqueCallId.length);
  } catch (err) {
    console.error("FAILED validation:", err.message);
  }
}

checkCall();
