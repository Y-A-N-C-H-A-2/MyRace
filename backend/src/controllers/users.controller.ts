import { Request, Response } from 'express';
import { z } from 'zod';
import * as usersService from '../services/users.service';

const patchProfileSchema = z
  .object({
    name: z.string().trim().min(1).max(60).optional(),
    mood: z.enum(['happy', 'fired', 'sleepy']).optional(),
  })
  .strict();

export async function getProfile(req: Request, res: Response): Promise<void> {
  res.json(await usersService.getProfile(req.userId!));
}

export async function patchProfile(req: Request, res: Response): Promise<void> {
  const patch = patchProfileSchema.parse(req.body ?? {});
  res.json(await usersService.updateProfile(req.userId!, patch));
}

export async function getStats(req: Request, res: Response): Promise<void> {
  res.json(await usersService.getStats(req.userId!));
}

export async function getOutfits(req: Request, res: Response): Promise<void> {
  res.json(await usersService.getOutfits(req.userId!));
}

export async function getTrophies(req: Request, res: Response): Promise<void> {
  res.json(await usersService.getTrophies(req.userId!));
}
