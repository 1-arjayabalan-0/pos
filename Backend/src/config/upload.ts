import multer from 'multer';
import fs from 'fs';

const allowedTypes = ['image/jpeg', 'image/png', 'image/jpg', 'image/webp', 'application/pdf'];

const FILE_SIZE_LIMIT = 15 * 1024 * 1024; // 15MB

const listingStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/listings';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `listing-${Date.now()}-${file.originalname}`);
  },
});

export const upload = multer({
  storage: listingStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (allowedTypes.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) and PDFs are allowed'));
  },
});

const profileStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/profiles';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `profile-${Date.now()}-${file.originalname}`);
  },
});

export const uploadProfile = multer({
  storage: profileStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (['image/jpeg', 'image/png', 'image/jpg'].includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) are allowed for profile'));
  },
});

const newsfeedStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/newsfeeds';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `newsfeed-${Date.now()}-${file.originalname}`);
  },
});

export const uploadNewsfeed = multer({
  storage: newsfeedStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (allowedTypes.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) and PDFs are allowed'));
  },
});

const jobpostingStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/jobpostings';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `jobposting-${Date.now()}-${file.originalname}`);
  },
});

export const uploadJobposting = multer({
  storage: jobpostingStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (allowedTypes.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) and PDFs are allowed'));
  },
});

const loadStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/loads';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `load-${Date.now()}-${file.originalname}`);
  },
});

export const uploadLoad = multer({
  storage: loadStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (allowedTypes.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) and PDFs are allowed'));
  },
});

const driverStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/drivers';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `driver-${Date.now()}-${file.originalname}`);
  },
});

export const uploadDriver = multer({
  storage: driverStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (allowedTypes.includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG) and PDFs are allowed'));
  },
});

const advertisementStorage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    const folder = 'uploads/advertisements';
    if (!fs.existsSync(folder)) fs.mkdirSync(folder, { recursive: true });
    cb(null, folder);
  },
  filename: (_req, file, cb) => {
    cb(null, `ad-${Date.now()}-${file.originalname}`);
  },
});

export const uploadAdvertisement = multer({
  storage: advertisementStorage,
  limits: { fileSize: FILE_SIZE_LIMIT },
  fileFilter: (_req, file, cb) => {
    if (['image/jpeg', 'image/png', 'image/jpg', 'image/webp'].includes(file.mimetype)) cb(null, true);
    else cb(new Error('Only images (JPG, PNG, WebP) are allowed for advertisements'));
  },
});
