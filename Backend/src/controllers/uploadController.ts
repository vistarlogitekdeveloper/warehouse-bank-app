import { Request, Response } from 'express';
import multer from 'multer';
import path from 'path';
import fs from 'fs';

const uploadDir = path.join(process.cwd(), 'uploads');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname) || '.jpg';
    cb(null, `wh-${uniqueSuffix}${ext}`);
  },
});

export const uploadMiddleware = multer({
  storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10 MB per photo
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Only image files are allowed'));
    }
  },
});

export const handleMultiplePhotoUpload = (req: Request, res: Response) => {
  try {
    const files = req.files as Express.Multer.File[];
    if (!files || files.length === 0) {
      return res.status(400).json({ error: 'No files uploaded' });
    }

    const host = req.get('host') || 'localhost:5000';
    const protocol = req.protocol || 'http';

    const uploadedUrls = files.map((file, idx) => ({
      url: `${protocol}://${host}/uploads/${file.filename}`,
      filename: file.filename,
      caption: file.originalname,
      isCover: idx === 0,
      orderIndex: idx,
    }));

    return res.status(201).json({
      message: `${files.length} photos uploaded successfully`,
      count: files.length,
      photos: uploadedUrls,
    });
  } catch (error: any) {
    console.error('Error handling upload:', error);
    return res.status(500).json({ error: 'Upload failed', details: error.message });
  }
};
