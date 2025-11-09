import winston from 'winston';
import { config } from '../config/env';

const logFormat = winston.format.combine(
  winston.format.timestamp({ format: 'YYYY-MM-DD HH:mm:ss' }),
  winston.format.errors({ stack: true }),
  winston.format.splat(),
  winston.format.json()
);

export const logger = winston.createLogger({
  level: config.nodeEnv === 'production' ? 'info' : 'debug',
  format: logFormat,
  defaultMeta: { service: 'mfalanga-backend' },
  transports: [
    // Écrire les logs d'erreur dans un fichier séparé
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    // Écrire tous les logs dans un fichier
    new winston.transports.File({ filename: 'logs/combined.log' }),
  ],
});

// En développement, aussi afficher dans la console
if (config.nodeEnv !== 'production') {
  logger.add(
    new winston.transports.Console({
      format: winston.format.combine(
        winston.format.colorize(),
        winston.format.simple()
      ),
    })
  );
}

export default logger;

