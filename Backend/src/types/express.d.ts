declare namespace Express {
  interface Request {
    user?: {
      userid: number;
      username: string;
      usertypeid: number;
    };
  }
}
