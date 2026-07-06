import { Request, Response } from 'express';
import { z } from 'zod';
import * as racesService from '../services/races.service';
import { durationFromWire } from '../lib/format';
import { badRequest } from '../lib/errors';

const createRaceSchema = z.object({
  name: z.string().trim().min(1, 'name is required').max(80),
  category: z.enum(['steps', 'pages', 'gym', 'mixed']),
  duration: z.enum(['3_days', '1_week', '2_weeks']),
  joinPolicy: z.enum(['friends', 'class', 'team', 'public']),
});

export async function getMine(req: Request, res: Response): Promise<void> {
  res.json(await racesService.getMine(req.userId!));
}

export async function getOpen(req: Request, res: Response): Promise<void> {
  res.json(await racesService.getOpen(req.userId!));
}

export async function create(req: Request, res: Response): Promise<void> {
  const body = createRaceSchema.parse(req.body);
  const duration = durationFromWire(body.duration);
  if (!duration) throw badRequest('INVALID_DURATION', 'duration must be 3_days|1_week|2_weeks');
  res.json(
    await racesService.create(req.userId!, {
      name: body.name,
      category: body.category,
      duration,
      joinPolicy: body.joinPolicy,
    }),
  );
}

export async function join(req: Request, res: Response): Promise<void> {
  res.json(await racesService.join(req.userId!, req.params.id!));
}

export async function getDetail(req: Request, res: Response): Promise<void> {
  res.json(await racesService.getDetail(req.userId!, req.params.id!));
}

export async function getPodium(req: Request, res: Response): Promise<void> {
  res.json(await racesService.getPodium(req.userId!, req.params.id!));
}
