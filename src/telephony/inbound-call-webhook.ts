/**
 * Stub for the inbound call webhook (e.g. a Twilio <Voice> webhook target).
 * This is the entry point of the call-time flow described in the
 * architecture doc (section 5, steps 1-2).
 *
 * Framework-agnostic on purpose — wire this handler into Express/Fastify/
 * Next.js route handlers once the telephony provider is chosen.
 */

import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

interface InboundCallPayload {
  calledNumber: string; // the tenant's phone number that was dialed
  callerNumber: string;
  callSid: string; // provider's unique ID for this call
}

export async function handleInboundCall(payload: InboundCallPayload) {
  // Step 1: resolve tenant by the dialed number.
  const tenant = await prisma.tenant.findFirst({
    where: { phoneNumbers: { has: payload.calledNumber } },
    include: { agentConfig: true },
  });

  if (!tenant) {
    // Unrecognized number — should not happen in production, but never
    // leave a caller in dead air. Fail toward a human, not toward silence.
    return respondWithFallbackMessage(
      "This line isn't set up yet. Please try again shortly."
    );
  }

  if (tenant.status !== "active") {
    return respondWithFallbackMessage(
      `${tenant.businessName} isn't currently taking automated calls.`
    );
  }

  // Step 2: create the call log row up front, so even a call that drops
  // immediately is recorded (never silently lose a call from analytics).
  const call = await prisma.callLog.create({
    data: {
      tenantId: tenant.id,
      callerNumber: payload.callerNumber,
    },
  });

  // Step 3: hand off to the conversation engine (STT -> LLM -> TTS loop).
  // This is intentionally out of scope for this stub — see
  // src/telephony/conversation-session.ts (not yet built) for where the
  // AI conversation engine attaches to the live audio stream, loads
  // tenant.agentConfig + catalog + overlay + FAQs as context, and calls
  // out to the adapter registry for order/booking writes.
  return startConversationSession(tenant, call.id, payload.callSid);
}

function respondWithFallbackMessage(message: string) {
  // TODO: return the provider-specific response that speaks `message`
  // and then either transfers or ends the call.
  return { action: "say_and_end", message };
}

function startConversationSession(
  tenant: { id: string },
  callId: string,
  callSid: string
) {
  // TODO: bridge the live call audio into the STT -> LLM -> TTS pipeline.
  return { action: "start_conversation", tenantId: tenant.id, callId, callSid };
}
