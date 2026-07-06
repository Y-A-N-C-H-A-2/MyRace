import { Request, Response } from 'express';
import * as friendsService from '../services/friends.service';

export async function getGroups(req: Request, res: Response): Promise<void> {
  res.json(await friendsService.getGroups(req.userId!));
}

export async function getSuggested(req: Request, res: Response): Promise<void> {
  res.json(await friendsService.getSuggested(req.userId!));
}

export async function addFriend(req: Request, res: Response): Promise<void> {
  res.json(await friendsService.addFriend(req.userId!, req.params.userId!));
}
