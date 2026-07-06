import { Request, Response } from 'express';
import * as activitiesService from '../services/activities.service';

export async function getToday(req: Request, res: Response): Promise<void> {
  res.json(await activitiesService.getToday(req.userId!));
}
