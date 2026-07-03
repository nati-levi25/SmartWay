declare namespace Express {
  interface Request {
    requestId?: string;
    correlationId?: string;
  }
}
