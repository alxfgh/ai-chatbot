import { PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import { nanoid } from 'nanoid';

const s3Client = new S3Client({
  region: process.env.AWS_REGION || 'eu-central',
  endpoint: process.env.AWS_S3_ENDPOINT,
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID!,
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY!,
  },
  forcePathStyle: true, // Required for most S3-compatible services
});

export interface UploadResult {
  url: string;
  pathname: string;
  contentType: string;
}

export async function uploadFile(
  file: Buffer | Uint8Array,
  filename: string,
  contentType: string
): Promise<UploadResult> {
  const bucket = process.env.AWS_S3_BUCKET;
  if (!bucket) {
    throw new Error('AWS_S3_BUCKET environment variable is not set');
  }

  // Generate a unique filename
  const extension = filename.split('.').pop();
  const uniqueFilename = `${nanoid()}.${extension}`;
  const key = `uploads/${uniqueFilename}`;

  try {
    const command = new PutObjectCommand({
      Bucket: bucket,
      Key: key,
      Body: file,
      ContentType: contentType,
      ACL: 'public-read', // Make files publicly readable
    });

    await s3Client.send(command);

    // Construct the public URL
    const baseUrl = process.env.AWS_S3_ENDPOINT?.replace(/^https?:\/\//, '');
    const url = `https://${baseUrl}/${key}`;

    return {
      url,
      pathname: uniqueFilename,
      contentType,
    };
  } catch (error) {
    console.error('S3 upload error:', error);
    throw new Error('Failed to upload file to S3');
  }
}
