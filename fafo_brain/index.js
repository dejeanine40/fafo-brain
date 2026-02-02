const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { logger } = require("firebase-functions");
const { GoogleGenerativeAI } = require("@google/generative-ai");
const admin = require("firebase-admin");

admin.initializeApp();

// PASTE YOUR KEY FROM AI STUDIO BETWEEN THE QUOTES BELOW
const genAI = new GoogleGenerativeAI(AIzaSyBsvuPB6Ys_dIGoAYJ7Xuq6YlLcbXQXTyc);
const model = genAI.getGenerativeModel({ model: "gemini-3-flash" });

exports.processLegalCase = onDocumentCreated("cases/{caseId}", async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;

    const caseData = snapshot.data();
    const caseId = event.params.caseId;

    logger.log(`Processing case ${caseId} for agent: ${caseData.agentId}`);

    const prompt = `
        You are the FAFO Legal Orchestrator for the agent: ${caseData.agentId}.
        User Location: ${caseData.data.location}
        Case Description: ${caseData.data.description}
        
        Provide a structured legal strategy for a non-lawyer including:
        1. Relevant Georgia or Federal statutes (cite specifically if possible).
        2. A clear 3-step action plan to address the issue.
        3. A professional draft of a "Notice of Dispute" or official letter.
        
        DISCLAIMER: Explicitly state this is NOT legal advice and FAFO is a self-help orchestration tool.
    `;

    try {
        const result = await model.generateContent(prompt);
        const responseText = result.response.text();

        // This saves Gemini's work back to your Firestore database
        await admin.firestore().collection("cases").doc(caseId).update({
            ai_strategy: responseText,
            status: "Strategy Generated",
            processed_at: admin.firestore.FieldValue.serverTimestamp()
        });
        
        logger.log(`Successfully generated strategy for ${caseId}`);

    } catch (error) {
        logger.error("Gemini AI Error:", error);
    }
});