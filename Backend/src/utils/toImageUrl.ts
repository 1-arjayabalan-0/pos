import { env } from '../config/env';

export const toImageUrl = (filePath: string | null | undefined): string | null => {
    if (!filePath) return null;
    const normalizedPath = filePath.replace(/\\/g, '/');
    const encodedPath = normalizedPath
        .split('/')
        .map(segment => encodeURIComponent(segment))
        .join('/');
    return `${env.APP_BASE_URL}/${encodedPath}`;
};
