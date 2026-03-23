import {
  CallHandler,
  ExecutionContext,
  Injectable,
  Logger,
  NestInterceptor,
} from '@nestjs/common';
import { Observable, throwError } from 'rxjs';
import { catchError, map } from 'rxjs/operators';

@Injectable()
export class LoggingInterceptor implements NestInterceptor {
  private readonly logger = new Logger(LoggingInterceptor.name);

  intercept(context: ExecutionContext, next: CallHandler): Observable<any> {
    const request = context.switchToHttp().getRequest();
    const { method, url, body } = request;

    return next.handle().pipe(
      map((response) => {
        // Filter out sensitive fields from the request body for logging
        const filteredRequestBody = this.filterSensitiveFields(body);
        this.logger.log(
          '-------------------------------------------------------------------',
        );
        this.logger.log(`Request Method: ${method}`);
        this.logger.log(`Request URL: ${url}`);
        if (
          filteredRequestBody &&
          Object.keys(filteredRequestBody).length > 0
        ) {
          this.logger.log(`Request Body: ${JSON.stringify(filteredRequestBody)}`);
        }
        // Filter out sensitive fields from the response for logging
        const filteredResponse = this.filterSensitiveFields(response);
        this.logger.log(`Response: ${JSON.stringify(filteredResponse)}`);
        return response; // Return the actual response unmodified
      }),
      catchError((error) => {
        // Do not log anything if there is an error
        return throwError(error);
      }),
    );
  }

  private filterSensitiveFields(data: any): any {
    const blacklist = [
      'password', 'refreshToken', 'accessToken', 'otp', 'otpCode',
      'email', 'fullName', 'dateOfBirth', 'token', 'newPassword', 'currentPassword',
    ];

    if (data && typeof data === 'object' && !Array.isArray(data)) {
      return Object.keys(data).reduce((acc, key) => {
        if (blacklist.includes(key)) {
          acc[key] = '[FILTERED]';
        } else if (
          key === 'image' &&
          typeof data[key] === 'string' &&
          data[key].startsWith('data:image')
        ) {
          // Filter base64 images
          acc[key] = '[FILTERED_BASE64_IMAGE]';
        } else if (
          typeof data[key] === 'string' &&
          data[key].length > 1000 &&
          data[key].includes('base64')
        ) {
          // Filter any large strings containing base64 data
          acc[key] = '[FILTERED_BASE64_DATA]';
        } else if (typeof data[key] === 'object' && data[key] !== null) {
          acc[key] = this.filterSensitiveFields(data[key]);
        } else {
          acc[key] = data[key];
        }
        return acc;
      }, {});
    } else if (Array.isArray(data)) {
      return data.map((item) => this.filterSensitiveFields(item));
    }

    return data;
  }
}
