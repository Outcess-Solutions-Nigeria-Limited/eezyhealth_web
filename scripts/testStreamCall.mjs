import { StreamClient } from '@stream-io/node-sdk';

const apiKey = process.env.STREAM_API_KEY;
const secret = process.env.STREAM_API_SECRET;
if (!apiKey || !secret) throw new Error('Set STREAM_API_KEY and STREAM_API_SECRET env vars');
const client = new StreamClient(apiKey, secret);

async function checkCall() {
  const callId = 'uQXhGmjUUAVjcyZDUxP8uE44tHx2-sGzfSmytI6Na00nMPPAeSbPCxgi1_audio_1741604085427';
  
  try {
    const response = await client.video.queryCalls({
      filter_conditions: { id: callId }
    });
    console.log(JSON.stringify(response.calls[0], null, 2));
  } catch (err) {
    console.error(err);
  }
}

checkCall();
