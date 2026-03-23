import { Injectable, InternalServerErrorException, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  S3Client,
  PutObjectCommand,
  DeleteObjectCommand,
  GetObjectCommand,
  CreateMultipartUploadCommand,
  CompleteMultipartUploadCommand,
  UploadPartCommand,
} from '@aws-sdk/client-s3';
import { Upload } from '@aws-sdk/lib-storage';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class S3Service {
  private readonly logger = new Logger(S3Service.name);
  private s3Client: S3Client;
  private s3ReadClient: S3Client;
  private bucketName: string;
  private region: string;
  private cloudFrontDomain: string;

  constructor(private configService: ConfigService) {
    this.region = this.configService.get<string>('AWS_REGION');
    this.bucketName = this.configService.get<string>('AWS_S3_BUCKET_NAME');
    this.cloudFrontDomain = this.configService.get<string>('CLOUDFRONT_DOMAIN');

    const credentials = {
      accessKeyId: this.configService.get<string>('AWS_ACCESS_KEY_ID'),
      secretAccessKey: this.configService.get<string>('AWS_SECRET_ACCESS_KEY'),
    };

    // Accelerated client for uploads
    this.s3Client = new S3Client({
      region: this.region,
      credentials,
      useAccelerateEndpoint: true,
    });

    // Standard client for presigned GET URLs (no acceleration needed)
    this.s3ReadClient = new S3Client({
      region: this.region,
      credentials,
    });
  }

  /**
   * Generates the public URL for a file
   * Uses CloudFront if configured, otherwise falls back to direct S3 URL
   */
  getPublicUrl(key: string): string {
    if (this.cloudFrontDomain) {
      // Use CloudFront for faster, cached delivery
      return `https://${this.cloudFrontDomain}/${key}`;
    }
    // Fallback to direct S3 URL
    return `https://${this.bucketName}.s3.${this.region}.amazonaws.com/${key}`;
  }

  /**
   * Returns the direct S3 URL (bypasses CloudFront)
   */
  getDirectS3Url(key: string): string {
    return `https://${this.bucketName}.s3.${this.region}.amazonaws.com/${key}`;
  }

  /**
   * Generates a presigned GET URL for private S3 objects
   * URL expires in 1 hour by default
   */
  async getPresignedGetUrl(key: string, expiresIn: number = 3600): Promise<string> {
    const command = new GetObjectCommand({
      Bucket: this.bucketName,
      Key: key,
    });
    return getSignedUrl(this.s3ReadClient, command, { expiresIn });
  }

  /**
   * Extracts the S3 key from a full URL (CloudFront or direct S3)
   */
  extractKeyFromUrl(fileUrl: string): string {
    const url = new URL(fileUrl);
    return url.pathname.substring(1);
  }

  async uploadFile(file: Express.Multer.File, folder: string = 'drills'): Promise<string> {
    try {
      const fileExtension = file.originalname.split('.').pop();
      const fileName = `${folder}/${uuidv4()}.${fileExtension}`;

      const upload = new Upload({
        client: this.s3Client,
        params: {
          Bucket: this.bucketName,
          Key: fileName,
          Body: file.buffer,
          ContentType: file.mimetype,
        },
      });

      await upload.done();

      // Return the public URL (CloudFront if configured, otherwise S3)
      return this.getPublicUrl(fileName);
    } catch (error) {
      this.logger.error('S3 Upload Error:', error);
      throw new InternalServerErrorException('Failed to upload file to S3');
    }
  }

  async uploadVideo(file: Express.Multer.File): Promise<string> {
    return this.uploadFile(file, 'drills/videos');
  }

  async deleteFile(fileUrl: string): Promise<void> {
    try {
      // Extract the key from the URL
      // Supports both formats:
      // - CloudFront: https://your-distribution.cloudfront.net/path/to/file.ext
      // - S3 Direct: https://bucketname.s3.region.amazonaws.com/path/to/file.ext
      const url = new URL(fileUrl);
      const key = url.pathname.substring(1); // Remove leading slash

      const command = new DeleteObjectCommand({
        Bucket: this.bucketName,
        Key: key,
      });

      await this.s3Client.send(command);
      this.logger.log(`Successfully deleted file from S3: ${key}`);
    } catch (error) {
      this.logger.error('S3 Delete Error:', error);
      // Don't throw error, just log it - we don't want to fail the deletion if S3 delete fails
    }
  }

  // ==========================================
  // Multipart Upload Methods for Large Files
  // ==========================================

  /**
   * Initiates a multipart upload and returns the uploadId and key
   */
  async initiateMultipartUpload(
    fileExtension: string,
    mimeType: string,
    folder: string = 'drills/videos',
  ): Promise<{ uploadId: string; key: string }> {
    try {
      const fileName = `${folder}/${uuidv4()}.${fileExtension}`;

      const command = new CreateMultipartUploadCommand({
        Bucket: this.bucketName,
        Key: fileName,
        ContentType: mimeType,
      });

      const response = await this.s3Client.send(command);

      if (!response.UploadId) {
        throw new InternalServerErrorException('Failed to initiate multipart upload');
      }

      this.logger.log(`Multipart upload initiated: ${fileName} (${response.UploadId})`);

      return {
        uploadId: response.UploadId,
        key: fileName,
      };
    } catch (error) {
      this.logger.error('S3 Initiate Multipart Upload Error:', error);
      throw new InternalServerErrorException('Failed to initiate multipart upload');
    }
  }

  /**
   * Generates a presigned URL for uploading a specific part
   */
  async generatePresignedUploadUrl(
    key: string,
    uploadId: string,
    partNumber: number,
  ): Promise<string> {
    try {
      const command = new UploadPartCommand({
        Bucket: this.bucketName,
        Key: key,
        UploadId: uploadId,
        PartNumber: partNumber,
      });

      // Presigned URL expires in 15 minutes
      const presignedUrl = await getSignedUrl(this.s3Client, command, { expiresIn: 900 });

      return presignedUrl;
    } catch (error) {
      this.logger.error('S3 Generate Presigned URL Error:', error);
      throw new InternalServerErrorException('Failed to generate presigned URL for part upload');
    }
  }

  /**
   * Completes the multipart upload after all parts are uploaded
   */
  async completeMultipartUpload(
    key: string,
    uploadId: string,
    parts: Array<{ PartNumber: number; ETag: string }>,
  ): Promise<string> {
    try {
      const command = new CompleteMultipartUploadCommand({
        Bucket: this.bucketName,
        Key: key,
        UploadId: uploadId,
        MultipartUpload: {
          Parts: parts.sort((a, b) => a.PartNumber - b.PartNumber),
        },
      });

      await this.s3Client.send(command);

      this.logger.log(`Multipart upload completed: ${key}`);

      // Return the public URL (CloudFront if configured for faster delivery, otherwise S3)
      return this.getPublicUrl(key);
    } catch (error) {
      this.logger.error('S3 Complete Multipart Upload Error:', error);
      throw new InternalServerErrorException('Failed to complete multipart upload');
    }
  }
}
