import { Request, Response } from 'express';
import { z } from 'zod';
import { badRequest } from '../lib/errors';
import * as snapchatService from '../services/snapchat.service';

const connectSchema = z.object({
  code: z.string().min(1),
  state: z.string().min(1),
});

export async function getAuthorizeUrl(req: Request, res: Response): Promise<void> {
  res.json(snapchatService.getAuthorizeUrl(req.userId!));
}

export async function connect(req: Request, res: Response): Promise<void> {
  const parsed = connectSchema.safeParse(req.body);
  if (!parsed.success) {
    throw badRequest('VALIDATION_ERROR', 'code and state are required');
  }
  res.json(await snapchatService.connect(req.userId!, parsed.data.code, parsed.data.state));
}

export async function disconnect(req: Request, res: Response): Promise<void> {
  res.json(await snapchatService.disconnect(req.userId!));
}
