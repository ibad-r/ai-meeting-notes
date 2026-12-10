import { logger } from "../../utils/logger.js";

export interface RetryOptions {
  maxAttempts?: number;
  baseDelayMs?: number;
  shouldRetry?: (error: unknown) => boolean;
}

export const withRetry = async <T>(
  operation: () => Promise<T>,
  {
    maxAttempts = 3,
    baseDelayMs = 600,
    shouldRetry = () => true,
  }: RetryOptions = {},
): Promise<T> => {
  let lastError: unknown;

  for (let attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      return await operation();
    } catch (error) {
      lastError = error;
      if (attempt === maxAttempts || !shouldRetry(error)) {
        break;
      }
      const delay = baseDelayMs * Math.pow(2, attempt - 1);
      logger.warn(`AI call attempt ${attempt} failed; retrying in ${delay}ms`);
      await new Promise((resolve) => setTimeout(resolve, delay));
    }
  }

  throw lastError;
};
