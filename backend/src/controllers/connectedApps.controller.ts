import { Request, Response } from 'express';
import * as connectedAppsService from '../services/connectedApps.service';

export async function list(req: Request, res: Response): Promise<void> {
  res.json(await connectedAppsService.list(req.userId!));
}

export async function toggle(req: Request, res: Response): Promise<void> {
  res.json(await connectedAppsService.toggle(req.userId!, req.params.id!));
}
