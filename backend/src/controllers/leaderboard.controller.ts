import { Request, Response } from 'express';
import * as leaderboardService from '../services/leaderboard.service';

export async function getLeaderboard(req: Request, res: Response): Promise<void> {
  const category = leaderboardService.parseCategory(req.query.category);
  res.json(await leaderboardService.getLeaderboard(req.userId!, category));
}
