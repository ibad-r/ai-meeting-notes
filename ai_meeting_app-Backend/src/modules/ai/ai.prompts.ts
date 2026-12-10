export interface PromptContext {
  title: string;
  meetingDate: string;
  participants: string[];
  rawNotes: string;
  summaryStyle?: string;
  outputFormat?: string;
  language?: string;
}

export const buildMeetingAnalysisPrompt = (ctx: PromptContext): string => {
  const style = ctx.summaryStyle || "concise";
  const format = ctx.outputFormat || "structured";
  const language = ctx.language || "English";
  const participantsList =
    ctx.participants.length > 0 ? ctx.participants.join(", ") : "Not specified";

  return [
    `You are MeetAI, an expert executive meeting analyst.`,
    `Analyze the following raw meeting notes and extract structured insights in ${language}.`,
    `Summary style: ${style}. Output format preference: ${format}.`,
    ``,
    `Meeting Title: ${ctx.title}`,
    `Meeting Date: ${ctx.meetingDate}`,
    `Participants: ${participantsList}`,
    ``,
    `Raw Meeting Notes:`,
    `"""`,
    ctx.rawNotes,
    `"""`,
    ``,
    `Return ONLY valid JSON matching this exact structure:`,
    `{`,
    `  "summary": "A clear, ${style} executive summary of what was discussed and decided.",`,
    `  "keyPoints": ["Concise key discussion point or decision 1", "..."],`,
    `  "actionItems": [`,
    `    { "text": "Actionable task description", "owner": "Owner name or Unassigned" }`,
    `  ],`,
    `  "deadlines": ["Date or milestone — description (owner if mentioned)"]`,
    `}`,
    ``,
    `Rules:`,
    `- Be factual and grounded strictly in the provided notes.`,
    `- Keep keyPoints between 2 and 6 items when possible.`,
    `- Extract every explicit or strongly implied task into actionItems with an owner if mentioned, else "Unassigned".`,
    `- Extract any dates/milestones into deadlines; return an empty array [] if none are mentioned.`,
  ].join("\n");
};
