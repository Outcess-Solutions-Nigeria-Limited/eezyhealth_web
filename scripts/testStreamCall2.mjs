import { StreamClient } from '@stream-io/node-sdk';

const apiKey = process.env.STREAM_API_KEY;
const secret = process.env.STREAM_API_SECRET;
if (!apiKey || !secret) throw new Error('Set STREAM_API_KEY and STREAM_API_SECRET env vars');
const client = new StreamClient(apiKey, secret);

async function checkCall() {
  const callId = 'test-call-id-with_underscores_123';
  
  try {
    const call = client.video.call("default", callId);
    await call.getOrCreate({
      data: {
        created_by_id: '123'
      }
    });
    console.log("SUCCESS creating call with underscores!");
  } catch (err) {
    console.error("FAILED validation:", err.message);
  }
}

checkCall();
