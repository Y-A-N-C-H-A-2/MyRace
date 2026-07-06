import { Request, Response } from 'express';
import { z } from 'zod';
import * as feedService from '../services/feed.service';

const querySchema = z.object({
  limit: z.coerce.number().int().min(1).max(50).default(10),
});

export async function getFeed(req: Request, res: Response): Promise<void> {
  const { limit } = querySchema.parse(req.query);
  res.json(await feedService.getFeed(req.userId!, limit));
}
