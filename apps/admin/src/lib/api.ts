import axios from "axios";

const API_BASE_URL =
  import.meta.env.VITE_API_URL || "http://localhost:3000";

if (import.meta.env.DEV) {
  console.log("VITE_API_URL:", import.meta.env.VITE_API_URL);
}

export const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    "Content-Type": "application/json",
  },
});

// Request interceptor to add auth token
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem("accessToken");
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Response interceptor to handle token refresh
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;

    // Handle 401 errors and try to refresh token
    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;

      const refreshToken = localStorage.getItem("refreshToken");
      if (refreshToken) {
        try {
          if (import.meta.env.DEV) console.log('Access token expired - attempting refresh...');

          // Call the correct refresh token endpoint
          const response = await axios.get(
            `${API_BASE_URL}/v1/authentication/refresh-token`,
            {
              headers: {
                Authorization: `Bearer ${refreshToken}`,
              },
            }
          );

          const { accessToken, refreshToken: newRefreshToken } = response.data.data;

          // Save new tokens
          localStorage.setItem("accessToken", accessToken);
          if (newRefreshToken) {
            localStorage.setItem("refreshToken", newRefreshToken);
          }

          if (import.meta.env.DEV) console.log('Token refreshed successfully');

          // Retry original request with new token
          originalRequest.headers.Authorization = `Bearer ${accessToken}`;
          return api(originalRequest);
        } catch (refreshError) {
          if (import.meta.env.DEV) console.error('Token refresh failed:', refreshError);

          // Clear tokens and redirect to login
          localStorage.removeItem("accessToken");
          localStorage.removeItem("refreshToken");
          window.location.href = "/login";
        }
      } else {
        // No refresh token available, redirect to login
        window.location.href = "/login";
      }
    }

    return Promise.reject(error);
  }
);

export interface LoginRequest {
  email: string;
  password: string;
}

export interface LoginResponse {
  statusCode: number;
  data: {
    accessToken: string;
    refreshToken: string;
  };
  message: string;
}

export interface User {
  uuid: string;
  email: string;
  fullName: string;
  role: string;
  isActive: boolean;
  isUserVerified: boolean;
  createdAt: string;
}

export interface Stats {
  totalUsers: number;
  activeUsers: number;
  verifiedUsers: number;
  inactiveUsers: number;
  unverifiedUsers: number;
  activeSessions?: number;
  usersByPosition?: Array<{ position: string; count: number }>;
  recentRegistrations?: number;
}

export interface UserSession {
  uuid: string;
  userId: string;
  loginTime: string;
  isLoggedOut: boolean;
  createdAt: string;
  updatedAt: string;
  userAgent?: string;
  ipAddress?: string;
  deviceType?: string;
  browser?: string;
  os?: string;
}

export interface UserActivity {
  uuid: string;
  userId: string;
  activityType: string;
  description?: string;
  metadata?: any;
  ipAddress?: string;
  userAgent?: string;
  createdAt: string;
}

export interface UserProgress {
  totalPoints: number;
  currentLevel: number;
  drillsCompleted: number;
  perfectDrills: number;
  currentStreak: number;
  bestStreak: number;
  totalRepsCompleted: number;
  totalCorrectReps: number;
  levelProgress: number;
  pointsToNextLevel: number;
  successRate: number;
  lastWorkoutAt?: string | null;
}

export interface UserDetail extends User {
  dateOfBirth?: string;
  position?: string;
  policyAgreement?: boolean;
  updatedAt?: string;
  statistics?: {
    totalSessions: number;
    activeSessions: number;
    lastLogin: string | null;
    accountAge: number;
  };
  userProgress?: UserProgress | null;
  recentSessions?: UserSession[];
  activeSessionsCount?: number;
  lastLogin?: string | null;
}

export interface UserQueryParams {
  page?: number;
  limit?: number;
  sortBy?: string;
  order?: 'asc' | 'desc';
  search?: string;
  role?: string;
  isActive?: boolean;
  isUserVerified?: boolean;
  position?: string;
}

export const authApi = {
  login: (data: LoginRequest) =>
    api.post<LoginResponse>("/authentication/user/login", data),
  logout: () => api.post("/authentication/user/logout"),
};

export const adminApi = {
  // Enhanced user queries with pagination
  getUsers: (params?: UserQueryParams) =>
    api.get<{
      statusCode: number;
      data: UserDetail[];
      pagination: {
        total: number;
        page: number;
        limit: number;
        totalPages: number;
      };
      message: string
    }>("/admin/users", { params }),

  getUserById: (id: string) =>
    api.get<{ statusCode: number; data: UserDetail; message: string }>(
      `/admin/users/${id}`
    ),

  getUserDetail: (id: string) =>
    api.get<{ statusCode: number; data: UserDetail; message: string }>(
      `/admin/users/${id}/detail`
    ),

  getStats: () =>
    api.get<{ statusCode: number; data: Stats; message: string }>(
      "/admin/stats"
    ),

  getEnhancedStats: () =>
    api.get<{ statusCode: number; data: Stats; message: string }>(
      "/admin/stats/overview"
    ),

  updateUser: (id: string, data: Partial<UserDetail>) =>
    api.patch<{ statusCode: number; data: UserDetail; message: string }>(
      `/admin/users/${id}`,
      data
    ),

  deleteUser: (id: string) =>
    api.delete(`/admin/users/${id}`),

  // Session management
  getUserSessions: (userId: string) =>
    api.get<{ statusCode: number; data: UserSession[]; message: string }>(
      `/admin/users/${userId}/sessions`
    ),

  logoutUserSession: (userId: string, sessionId: string) =>
    api.delete(`/admin/users/${userId}/sessions/${sessionId}`),

  logoutAllUserSessions: (userId: string) =>
    api.post(`/admin/users/${userId}/logout-all`),

  // Activity logs
  getUserActivity: (userId: string, limit?: number) =>
    api.get<{ statusCode: number; data: UserActivity[]; message: string }>(
      `/admin/users/${userId}/activity`,
      { params: { limit } }
    ),

  // Password management
  resetUserPassword: (userId: string) =>
    api.post(`/admin/users/${userId}/reset-password`),

  resendVerificationEmail: (userId: string) =>
    api.post(`/admin/users/${userId}/resend-verification`),

  // Export
  exportUsers: (params?: UserQueryParams) =>
    api.get("/admin/users/export/csv", {
      params,
      responseType: 'blob'
    }),
};

// Define interfaces before using them
export interface DrillCategory {
  uuid: string;
  title: string;
  image: string;
  createdAt: string;
  updatedAt: string;
}

export interface Drill {
  uuid: string;
  categoryId: string;
  title: string;
  image: string;
  videoUrl: string;
  touches?: string;
  reps?: string;
  time?: string;
  timeUnit?: string;
  distanceFeet?: number;
  distanceMeters?: number;
  level: string;
  ageGroup: string;
  improves: string[];
  equipment: any[];
  showTitle?: boolean;
  drillType?: string; // 'with_timer', 'without_timer', 'goal'
  timerPerRep?: number; // Timer per rep in seconds (for 'with_timer' type)
  breakTimeBetweenReps?: number; // Break time in seconds (default 10, for 'with_timer' and 'without_timer')
  drillSubtype?: string; // 'normal', 'left_right_feet', 'left_right_both_feet'
  numberOfShoots?: number; // Number of shoots/shots (for 'goal' drill type)
  targetGoals?: number; // Number of goals required to complete (for 'goal' drill type)
  createdAt: string;
  updatedAt: string;
}

export interface Improve {
  uuid: string;
  name: string;
  icon?: string;
  createdAt: string;
  updatedAt: string;
}

export interface SessionPlan {
  uuid: string;
  name: string;
  image: string;
  level: string; // 'Beginner' or 'Advanced'
  createdAt: string;
  updatedAt: string;
  drills?: Array<{
    uuid: string;
    sessionId: string;
    drillId: string;
    order: number;
    drill?: Drill;
  }>;
}

export interface DrillWithSessionUsage extends Drill {
  usedInSessions: Array<{ uuid: string; name: string }>;
  categoryTitle?: string | null;
}

export const drillsApi = {
  getCategories: () =>
    api.get<{ statusCode: number; data: DrillCategory[]; message: string }>(
      "/drills/categories"
    ),
  createCategory: (data: { title: string; image: string }) =>
    api.post("/drills/categories", data),
  updateCategory: (id: string, data: { title?: string; image?: string }) =>
    api.patch(`/drills/categories/${id}`, data),
  deleteCategory: (id: string) => api.delete(`/drills/categories/${id}`),
  getDrillsByCategory: (categoryId: string) =>
    api.get<{ statusCode: number; data: Drill[]; message: string }>(
      `/drills/categories/${categoryId}/drills`
    ),
  createDrill: (data: any) => api.post("/drills", data),
  updateDrill: (id: string, data: any) => api.patch(`/drills/${id}`, data),
  deleteDrill: (id: string) => api.delete(`/drills/${id}`),
  uploadVideo: (file: File, onProgress?: (progress: number) => void, abortSignal?: AbortSignal) => {
    const formData = new FormData();
    formData.append("video", file);
    return api.post<{
      statusCode: number;
      data: { videoUrl: string };
      message: string;
    }>("/drills/upload-video", formData, {
      headers: {
        "Content-Type": "multipart/form-data",
      },
      onUploadProgress: (progressEvent) => {
        if (progressEvent.total) {
          const percentCompleted = Math.round(
            (progressEvent.loaded * 100) / progressEvent.total
          );
          onProgress?.(percentCompleted);
        }
      },
      signal: abortSignal,
    });
  },
  // Multipart upload methods for large videos
  initiateMultipartUpload: (fileExtension: string, mimeType: string) => {
    return api.post<{
      statusCode: number;
      data: { uploadId: string; key: string };
      message: string;
    }>("/drills/upload-video/multipart/initiate", {
      fileExtension,
      mimeType,
    });
  },
  getPresignedPartUrl: (key: string, uploadId: string, partNumber: number) => {
    return api.post<{
      statusCode: number;
      data: { presignedUrl: string };
      message: string;
    }>("/drills/upload-video/multipart/presign-part", {
      key,
      uploadId,
      partNumber,
    });
  },
  uploadPartToS3: async (
    presignedUrl: string,
    chunk: Blob,
    abortSignal?: AbortSignal
  ): Promise<string> => {
    const response = await fetch(presignedUrl, {
      method: "PUT",
      body: chunk,
      signal: abortSignal,
    });

    if (!response.ok) {
      throw new Error(`Failed to upload part: ${response.statusText}`);
    }

    // S3 returns ETag in response headers
    const etag = response.headers.get("ETag");
    if (!etag) {
      throw new Error("No ETag returned from S3");
    }

    return etag;
  },
  completeMultipartUpload: (
    key: string,
    uploadId: string,
    parts: Array<{ PartNumber: number; ETag: string }>
  ) => {
    return api.post<{
      statusCode: number;
      data: { videoUrl: string };
      message: string;
    }>("/drills/upload-video/multipart/complete", {
      key,
      uploadId,
      parts,
    });
  },
  reorderDrills: (drills: Array<{ id: string; sortOrder: number }>) =>
    api.patch("/drills/reorder", { drills }),
};

export const improvesApi = {
  getAll: () =>
    api.get<{ statusCode: number; data: Improve[]; message: string }>(
      "/improves"
    ),
  create: (data: { name: string; icon?: string }) =>
    api.post("/improves", data),
  update: (id: string, data: { name?: string; icon?: string }) =>
    api.patch(`/improves/${id}`, data),
  delete: (id: string) => api.delete(`/improves/${id}`),
};

export const sessionsApi = {
  getSessions: () =>
    api.get<{ statusCode: number; data: SessionPlan[]; message: string }>(
      "/session-plans"
    ),
  getSession: (id: string) =>
    api.get<{ statusCode: number; data: SessionPlan; message: string }>(
      `/session-plans/${id}`
    ),
  createSession: (data: {
    name: string;
    image: string;
    level?: string;
    drills: Array<{ drillId: string; order: number }>;
  }) =>
    api.post<{ statusCode: number; data: SessionPlan; message: string }>(
      "/session-plans",
      data
    ),
  updateSession: (
    id: string,
    data: {
      name?: string;
      image?: string;
      level?: string;
      drills?: Array<{ drillId: string; order: number }>;
    }
  ) =>
    api.patch<{ statusCode: number; data: SessionPlan; message: string }>(
      `/session-plans/${id}`,
      data
    ),
  deleteSession: (id: string) =>
    api.delete<{ statusCode: number; message: string }>(
      `/session-plans/${id}`
    ),
  getDrillsWithSessionUsage: () =>
    api.get<{
      statusCode: number;
      data: DrillWithSessionUsage[];
      message: string;
    }>("/session-plans/drills/usage"),
};

// Training Plans (read-only for admin)
export interface TrainingPlan {
  uuid: string;
  userId: string;
  durationDays: number;
  daysPerWeek: number;
  preferredDays: string[];
  level: string;
  startDate: string;
  endDate: string;
  status: string;
  createdAt: string;
  updatedAt: string;
  user?: {
    email: string;
    fullName: string;
  } | null;
  progress?: {
    totalDays: number;
    completedDays: number;
    percentage: number;
  };
  days?: TrainingPlanDay[];
  events?: PlanEvent[];
}

export interface TrainingPlanDay {
  uuid: string;
  planId: string;
  sessionId: string | null;
  date: string;
  dayOrder: number;
  isCompleted: boolean;
  completedAt: string | null;
  session?: { uuid: string; name: string; image: string; level: string };
}

export interface PlanEvent {
  uuid: string;
  userId: string;
  planId: string | null;
  title: string;
  date: string;
  note: string | null;
  color: string | null;
}

// Notifications (admin)
export interface AdminNotification {
  uuid: string;
  userId: string;
  type: string;
  title: string;
  body: string;
  referenceType: string | null;
  referenceId: string | null;
  isRead: boolean;
  isSent: boolean;
  scheduledAt: string;
  sentAt: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface NotificationSetting {
  uuid: string;
  key: string;
  value: string;
}

export interface NotificationStats {
  total: number;
  sent: number;
  pending: number;
  trainingReminders: number;
  eventReminders: number;
  motivationNotifications: number;
}

export interface MotivationContent {
  uuid: string;
  title: string;
  body: string;
  ruleType: 'inactivity' | 'periodic';
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface MotivationStats {
  totalContent: number;
  activeContent: number;
  inactivityContent: number;
  periodicContent: number;
  totalSent: number;
  inactivitySent: number;
  periodicSent: number;
}

export interface MotivationLog {
  uuid: string;
  userId: string;
  contentId: string;
  ruleType: 'inactivity' | 'periodic';
  notificationId: string | null;
  createdAt: string;
  userFullName: string | null;
  userEmail: string | null;
  contentTitle: string | null;
  contentBody: string | null;
  isSent: boolean | null;
  sentAt: string | null;
  isCancelled: boolean | null;
}

export const notificationsApi = {
  getAll: (params?: { page?: number; limit?: number; type?: string; status?: string; userId?: string }) =>
    api.get<{
      statusCode: number;
      data: AdminNotification[];
      pagination: { total: number; page: number; limit: number; totalPages: number };
      message: string;
    }>("/notifications/admin", { params }),

  deleteNotification: (id: string) =>
    api.delete(`/notifications/admin/${id}`),

  dispatchNotification: (id: string) =>
    api.patch(`/notifications/admin/${id}/send`),

  getNotificationReference: (id: string) =>
    api.get<{
      statusCode: number;
      data: {
        referenceType: string;
        data: any;
      } | null;
      message: string;
    }>(`/notifications/admin/${id}/reference`),

  getSettings: () =>
    api.get<{ statusCode: number; data: NotificationSetting[]; message: string }>(
      "/notifications/admin/settings"
    ),

  updateSetting: (data: { key: string; value: string }) =>
    api.patch("/notifications/admin/settings", data),

  getStats: () =>
    api.get<{ statusCode: number; data: NotificationStats; message: string }>(
      "/notifications/admin/stats"
    ),

  sendNotification: (data: { title: string; body: string; userId?: string; userIds?: string[] }) =>
    api.post<{
      statusCode: number;
      data: { sentCount: number; totalTargeted: number };
      message: string;
    }>("/notifications/admin/send", data),

  getUsersWithTokens: () =>
    api.get<{
      statusCode: number;
      data: Array<{ userId: string; tokenCount: number }>;
      message: string;
    }>("/notifications/admin/users-with-tokens"),

  getUserDevices: (userId: string) =>
    api.get<{
      statusCode: number;
      data: Array<{
        uuid: string;
        token: string;
        platform: string;
        isActive: boolean;
        createdAt: string;
        updatedAt: string;
      }>;
      message: string;
    }>(`/notifications/admin/users/${userId}/devices`),

  // Motivation content
  getMotivationContent: (params?: { page?: number; limit?: number; ruleType?: string }) =>
    api.get<{
      statusCode: number;
      data: MotivationContent[];
      pagination: { total: number; page: number; limit: number; totalPages: number };
      message: string;
    }>("/notifications/admin/motivation/content", { params }),

  createMotivationContent: (data: { title: string; body: string; ruleType: string }) =>
    api.post<{ statusCode: number; data: MotivationContent; message: string }>(
      "/notifications/admin/motivation/content",
      data,
    ),

  updateMotivationContent: (id: string, data: { title?: string; body?: string; ruleType?: string; isActive?: boolean }) =>
    api.patch<{ statusCode: number; data: MotivationContent; message: string }>(
      `/notifications/admin/motivation/content/${id}`,
      data,
    ),

  deleteMotivationContent: (id: string) =>
    api.delete(`/notifications/admin/motivation/content/${id}`),

  getMotivationStats: () =>
    api.get<{ statusCode: number; data: MotivationStats; message: string }>(
      "/notifications/admin/motivation/stats",
    ),

  getMotivationLogs: (params?: { page?: number; limit?: number; ruleType?: string; userId?: string }) =>
    api.get<{
      statusCode: number;
      data: MotivationLog[];
      pagination: { total: number; page: number; limit: number; totalPages: number };
      message: string;
    }>("/notifications/admin/motivation/logs", { params }),
};

export interface AppRating {
  uuid: string;
  userId: string;
  rating: number;
  review: string | null;
  appVersion: string | null;
  platform: string | null;
  createdAt: string;
  updatedAt: string;
  userFullName?: string | null;
  userEmail?: string | null;
}

export interface RatingStats {
  total: number;
  average: number;
  distribution: Record<string, number>;
  recentCount: number;
}

export const ratingsApi = {
  getAll: (params?: { page?: number; limit?: number; rating?: number }) =>
    api.get<{
      statusCode: number;
      ratings: AppRating[];
      pagination: { total: number; page: number; limit: number; totalPages: number };
    }>("/admin/ratings", { params }),

  getStats: () =>
    api.get<{ statusCode: number; data: RatingStats; message: string }>(
      "/admin/ratings/stats"
    ),
};

export const trainingPlansApi = {
  getAll: () =>
    api.get<{ statusCode: number; data: TrainingPlan[]; message: string }>(
      "/training-plans/admin"
    ),
  getDetail: (id: string) =>
    api.get<{ statusCode: number; data: TrainingPlan; message: string }>(
      `/training-plans/admin/${id}`
    ),
};
