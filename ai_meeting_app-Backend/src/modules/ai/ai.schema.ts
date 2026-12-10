import { z } from "zod";

export const aiActionItemSchema = z.object({
  text: z.string().min(1),
  owner: z.string().min(1).default("Unassigned"),
});

export const aiMeetingOutputSchema = z.object({
  summary: z.string().min(1),
  keyPoints: z.array(z.string().min(1)).default([]),
  actionItems: z.array(aiActionItemSchema).default([]),
  deadlines: z.array(z.string().min(1)).default([]),
});

export type AiMeetingOutput = z.infer<typeof aiMeetingOutputSchema>;
