import { z } from "zod";

export const createMeetingSchema = z.object({
  title: z.string().trim().min(1, "Meeting title is required").max(255),
  meetingDate: z.string().trim().min(1, "Meeting date is required").max(32),
  meetingTime: z.string().trim().max(32).optional(),
  duration: z.string().trim().max(40).optional(),
  participants: z.array(z.string().trim().min(1)).default([]),
  rawNotes: z
    .string()
    .trim()
    .min(1, "Meeting notes are required")
    .max(3000, "Meeting notes cannot exceed 3000 characters"),
});

export const updateMeetingSchema = z.object({
  title: z.string().trim().min(1).max(255).optional(),
  meetingDate: z.string().trim().min(1).max(32).optional(),
  meetingTime: z.string().trim().max(32).nullable().optional(),
  duration: z.string().trim().max(40).nullable().optional(),
  participants: z.array(z.string().trim().min(1)).optional(),
  rawNotes: z.string().trim().min(1).max(3000).optional(),
});

export const updateTaskSchema = z.object({
  isDone: z.boolean().optional(),
  text: z.string().trim().min(1).max(500).optional(),
  owner: z.string().trim().min(1).max(120).optional(),
});

export type CreateMeetingDto = z.infer<typeof createMeetingSchema>;
export type UpdateMeetingDto = z.infer<typeof updateMeetingSchema>;
export type UpdateTaskDto = z.infer<typeof updateTaskSchema>;
