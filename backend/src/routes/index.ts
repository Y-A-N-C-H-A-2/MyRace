import { Router } from 'express';
import { authenticate } from '../middleware/authenticate';
import { asyncHandler } from '../lib/asyncHandler';
import { authRouter } from './auth.routes';
import * as usersController from '../controllers/users.controller';
import * as activitiesController from '../controllers/activities.controller';
import * as feedController from '../controllers/feed.controller';
import * as racesController from '../controllers/races.controller';
import * as leaderboardController from '../controllers/leaderboard.controller';
import * as friendsController from '../controllers/friends.controller';
import * as connectedAppsController from '../controllers/connectedApps.controller';
import * as snapchatController from '../controllers/snapchat.controller';

export const apiRouter = Router();

// -- Auth (public + /me) ----------------------------------------------------
apiRouter.use('/auth', authRouter);

// -- Everything below requires a valid access token ---------------------------
apiRouter.use(authenticate);

// Profile
apiRouter.get('/users/me/profile', asyncHandler(usersController.getProfile));
apiRouter.patch('/users/me/profile', asyncHandler(usersController.patchProfile));
apiRouter.get('/users/me/stats', asyncHandler(usersController.getStats));
apiRouter.get('/users/me/outfits', asyncHandler(usersController.getOutfits));
apiRouter.get('/users/me/trophies', asyncHandler(usersController.getTrophies));

// Today's activity
apiRouter.get('/activities/today', asyncHandler(activitiesController.getToday));

// Friend activity feed
apiRouter.get('/feed', asyncHandler(feedController.getFeed));

// Races
apiRouter.get('/races/mine', asyncHandler(racesController.getMine));
apiRouter.get('/races/open', asyncHandler(racesController.getOpen));
apiRouter.post('/races', asyncHandler(racesController.create));
apiRouter.post('/races/:id/join', asyncHandler(racesController.join));
apiRouter.get('/races/:id/podium', asyncHandler(racesController.getPodium));
apiRouter.get('/races/:id', asyncHandler(racesController.getDetail));

// Leaderboards
apiRouter.get('/leaderboard', asyncHandler(leaderboardController.getLeaderboard));

// Friends & groups
apiRouter.get('/friends/groups', asyncHandler(friendsController.getGroups));
apiRouter.get('/friends/suggested', asyncHandler(friendsController.getSuggested));
apiRouter.post('/friends/:userId/add', asyncHandler(friendsController.addFriend));

// Connected apps
apiRouter.get('/connected-apps', asyncHandler(connectedAppsController.list));
apiRouter.post('/connected-apps/:id/toggle', asyncHandler(connectedAppsController.toggle));

// Snapchat Bitmoji (Snap Kit Login Kit OAuth)
apiRouter.get('/integrations/snapchat/authorize-url', asyncHandler(snapchatController.getAuthorizeUrl));
apiRouter.post('/integrations/snapchat/connect', asyncHandler(snapchatController.connect));
apiRouter.delete('/integrations/snapchat', asyncHandler(snapchatController.disconnect));
