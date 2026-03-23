import { useEffect, useState } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import { adminApi } from '../lib/api';
import type { UserDetail as UserDetailType, UserSession, UserActivity } from '../lib/api';
import Layout from '../components/Layout';
import { toast } from 'react-toastify';

type TabType = 'overview' | 'sessions' | 'activity';

export default function UserDetail() {
  const { userId } = useParams<{ userId: string }>();
  const navigate = useNavigate();
  const [user, setUser] = useState<UserDetailType | null>(null);
  const [sessions, setSessions] = useState<UserSession[]>([]);
  const [activities, setActivities] = useState<UserActivity[]>([]);
  const [loading, setLoading] = useState(true);
  const [activeTab, setActiveTab] = useState<TabType>('overview');
  // @ts-ignore - showEditModal will be used for future edit functionality
  const [showEditModal, setShowEditModal] = useState(false);

  useEffect(() => {
    if (userId) {
      loadUserDetail();
    }
  }, [userId]);

  useEffect(() => {
    if (userId && activeTab === 'sessions') {
      loadSessions();
    } else if (userId && activeTab === 'activity') {
      loadActivity();
    }
  }, [activeTab, userId]);

  const loadUserDetail = async () => {
    try {
      setLoading(true);
      const response = await adminApi.getUserDetail(userId!);
      setUser(response.data.data);
    } catch (error) {
      console.error('Failed to load user detail:', error);
      toast.error('Failed to load user detail');
    } finally {
      setLoading(false);
    }
  };

  const loadSessions = async () => {
    try {
      const response = await adminApi.getUserSessions(userId!);
      setSessions(response.data.data);
    } catch (error) {
      console.error('Failed to load sessions:', error);
      toast.error('Failed to load sessions');
    }
  };

  const loadActivity = async () => {
    try {
      const response = await adminApi.getUserActivity(userId!, 50);
      setActivities(response.data.data);
    } catch (error) {
      console.error('Failed to load activity:', error);
      toast.error('Failed to load activity');
    }
  };

  const handleLogoutSession = async (sessionId: string) => {
    if (!confirm('Are you sure you want to force logout this session?')) return;

    try {
      await adminApi.logoutUserSession(userId!, sessionId);
      toast.success('Session logged out successfully');
      loadSessions();
      loadUserDetail();
    } catch (error) {
      console.error('Failed to logout session:', error);
      toast.error('Failed to logout session');
    }
  };

  const handleLogoutAllSessions = async () => {
    if (!confirm('Are you sure you want to force logout ALL sessions for this user?')) return;

    try {
      await adminApi.logoutAllUserSessions(userId!);
      toast.success('All sessions logged out successfully');
      loadSessions();
      loadUserDetail();
    } catch (error) {
      console.error('Failed to logout all sessions:', error);
      toast.error('Failed to logout all sessions');
    }
  };

  const handleResetPassword = async () => {
    if (!confirm('Send password reset OTP to this user?')) return;

    try {
      await adminApi.resetUserPassword(userId!);
      toast.success('Password reset OTP sent to user email');
    } catch (error) {
      console.error('Failed to send password reset:', error);
      toast.error('Failed to send password reset');
    }
  };

  const handleResendVerification = async () => {
    if (!confirm('Resend verification email to this user?')) return;

    try {
      await adminApi.resendVerificationEmail(userId!);
      toast.success('Verification email sent successfully');
    } catch (error) {
      console.error('Failed to send verification email:', error);
      toast.error('Failed to send verification email');
    }
  };

  const handleToggleActive = async () => {
    if (!user) return;

    const action = user.isActive ? 'deactivate' : 'activate';
    if (!confirm(`Are you sure you want to ${action} this user?`)) return;

    try {
      await adminApi.updateUser(userId!, { isActive: !user.isActive });
      toast.success(`User ${action}d successfully`);
      loadUserDetail();
    } catch (error) {
      console.error(`Failed to ${action} user:`, error);
      toast.error(`Failed to ${action} user`);
    }
  };

  if (loading) {
    return (
      <Layout>
        <div className="p-8">
          <div className="text-center py-12">
            <div className="text-gray-500">Loading user details...</div>
          </div>
        </div>
      </Layout>
    );
  }

  if (!user) {
    return (
      <Layout>
        <div className="p-8">
          <div className="text-center py-12">
            <div className="text-red-500">User not found</div>
          </div>
        </div>
      </Layout>
    );
  }

  return (
    <Layout>
      <div className="p-8">
        {/* Header */}
        <div className="mb-6">
          <button
            onClick={() => navigate('/users')}
            className="text-blue-600 hover:text-blue-800 mb-4"
          >
            ← Back to Users
          </button>

          <div className="flex justify-between items-start">
            <div>
              <h1 className="text-3xl font-bold text-gray-900">{user.fullName || 'User Details'}</h1>
              <p className="text-gray-600 mt-1">{user.email}</p>
            </div>

            <div className="flex gap-2">
              <button
                onClick={handleToggleActive}
                className={`px-4 py-2 rounded-lg text-white ${
                  user.isActive
                    ? 'bg-red-600 hover:bg-red-700'
                    : 'bg-green-600 hover:bg-green-700'
                }`}
              >
                {user.isActive ? 'Deactivate' : 'Activate'}
              </button>
              <button
                onClick={() => setShowEditModal(true)}
                className="px-4 py-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700"
              >
                Edit User
              </button>
            </div>
          </div>
        </div>

        {/* Tabs */}
        <div className="border-b border-gray-200 mb-6">
          <nav className="-mb-px flex space-x-8">
            <button
              onClick={() => setActiveTab('overview')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'overview'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              Overview
            </button>
            <button
              onClick={() => setActiveTab('sessions')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'sessions'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              Sessions ({user.statistics?.activeSessions || 0} active)
            </button>
            <button
              onClick={() => setActiveTab('activity')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'activity'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              Activity
            </button>
          </nav>
        </div>

        {/* Tab Content */}
        {activeTab === 'overview' && (
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* User Information */}
            <div className="bg-white shadow rounded-lg p-6">
              <h2 className="text-xl font-bold mb-4">User Information</h2>
              <dl className="space-y-3">
                <div>
                  <dt className="text-sm font-medium text-gray-500">Email</dt>
                  <dd className="mt-1 text-sm text-gray-900">{user.email}</dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Full Name</dt>
                  <dd className="mt-1 text-sm text-gray-900">{user.fullName || 'N/A'}</dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Date of Birth</dt>
                  <dd className="mt-1 text-sm text-gray-900">
                    {user.dateOfBirth ? new Date(user.dateOfBirth).toLocaleDateString() : 'N/A'}
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Position</dt>
                  <dd className="mt-1 text-sm text-gray-900">{user.position || 'N/A'}</dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Role</dt>
                  <dd className="mt-1">
                    <span
                      className={`px-2 inline-flex text-xs leading-5 font-semibold rounded-full ${
                        user.role === 'SUPER_ADMIN'
                          ? 'bg-gradient-to-r from-gold-start to-gold-middle text-white'
                          : 'bg-gray-100 text-gray-800'
                      }`}
                    >
                      {user.role}
                    </span>
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Status</dt>
                  <dd className="mt-1">
                    <span className={`text-sm ${user.isActive ? 'text-green-600' : 'text-red-600'}`}>
                      {user.isActive ? 'Active' : 'Inactive'}
                    </span>
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Verification Status</dt>
                  <dd className="mt-1">
                    <span className={`text-sm ${user.isUserVerified ? 'text-green-600' : 'text-yellow-600'}`}>
                      {user.isUserVerified ? 'Verified' : 'Unverified'}
                    </span>
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Account Created</dt>
                  <dd className="mt-1 text-sm text-gray-900">
                    {new Date(user.createdAt).toLocaleString()}
                  </dd>
                </div>
              </dl>
            </div>

            {/* Statistics */}
            <div className="bg-white shadow rounded-lg p-6">
              <h2 className="text-xl font-bold mb-4">Statistics</h2>
              <dl className="space-y-3">
                <div>
                  <dt className="text-sm font-medium text-gray-500">Total Sessions</dt>
                  <dd className="mt-1 text-2xl font-semibold text-gray-900">
                    {user.statistics?.totalSessions || 0}
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Active Sessions</dt>
                  <dd className="mt-1 text-2xl font-semibold text-green-600">
                    {user.statistics?.activeSessions || 0}
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Last Login</dt>
                  <dd className="mt-1 text-sm text-gray-900">
                    {user.statistics?.lastLogin
                      ? new Date(user.statistics.lastLogin).toLocaleString()
                      : 'Never'}
                  </dd>
                </div>
                <div>
                  <dt className="text-sm font-medium text-gray-500">Account Age</dt>
                  <dd className="mt-1 text-sm text-gray-900">
                    {user.statistics?.accountAge} days
                  </dd>
                </div>
              </dl>
            </div>

            {/* Level Progress */}
            {user.userProgress && (
              <div className="bg-white shadow rounded-lg p-6 lg:col-span-2">
                <h2 className="text-xl font-bold mb-4">Training Progress</h2>

                {/* Level & Points */}
                <div className="flex items-center justify-between mb-6">
                  <div className="flex items-center space-x-4">
                    <div className="w-16 h-16 rounded-full bg-gradient-to-br from-yellow-400 to-yellow-600 flex items-center justify-center shadow-lg">
                      <span className="text-2xl font-bold text-white">
                        {user.userProgress.currentLevel}
                      </span>
                    </div>
                    <div>
                      <p className="text-2xl font-bold text-gray-900">
                        Level {user.userProgress.currentLevel}
                      </p>
                      <p className="text-sm text-gray-500">
                        {user.userProgress.totalPoints} total points
                      </p>
                    </div>
                  </div>

                  <div className="text-right">
                    <p className="text-sm font-medium text-gray-500">Next Level</p>
                    <p className="text-lg font-bold text-yellow-600">
                      {user.userProgress.pointsToNextLevel} pts to go
                    </p>
                  </div>
                </div>

                {/* Progress Bar */}
                <div className="mb-6">
                  <div className="flex justify-between mb-2">
                    <span className="text-sm font-medium text-gray-700">Level Progress</span>
                    <span className="text-sm font-bold text-yellow-600">
                      {user.userProgress.levelProgress.toFixed(1)}%
                    </span>
                  </div>
                  <div className="w-full bg-gray-200 rounded-full h-3 overflow-hidden">
                    <div
                      className="bg-gradient-to-r from-yellow-400 to-yellow-600 h-3 rounded-full transition-all duration-500 shadow-md"
                      style={{ width: `${user.userProgress.levelProgress}%` }}
                    ></div>
                  </div>
                </div>

                {/* Stats Grid */}
                <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Drills Completed</p>
                    <p className="text-2xl font-bold text-gray-900">
                      {user.userProgress.drillsCompleted}
                    </p>
                  </div>
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Perfect Drills</p>
                    <p className="text-2xl font-bold text-green-600">
                      {user.userProgress.perfectDrills}
                    </p>
                  </div>
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Best Streak</p>
                    <p className="text-2xl font-bold text-blue-600">
                      {user.userProgress.bestStreak}
                    </p>
                  </div>
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Success Rate</p>
                    <p className="text-2xl font-bold text-purple-600">
                      {user.userProgress.successRate.toFixed(1)}%
                    </p>
                  </div>
                </div>

                {/* Reps Stats */}
                <div className="mt-4 grid grid-cols-2 gap-4">
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Total Reps</p>
                    <p className="text-xl font-bold text-gray-900">
                      {user.userProgress.totalRepsCompleted}
                    </p>
                  </div>
                  <div className="bg-gray-50 rounded-lg p-4">
                    <p className="text-xs text-gray-500 mb-1">Correct Reps</p>
                    <p className="text-xl font-bold text-green-600">
                      {user.userProgress.totalCorrectReps}
                    </p>
                  </div>
                </div>

                {/* Last Workout */}
                {user.userProgress.lastWorkoutAt && (
                  <div className="mt-4 text-sm text-gray-500">
                    Last workout: {new Date(user.userProgress.lastWorkoutAt).toLocaleString()}
                  </div>
                )}
              </div>
            )}

            {/* Quick Actions */}
            <div className="bg-white shadow rounded-lg p-6 lg:col-span-2">
              <h2 className="text-xl font-bold mb-4">Quick Actions</h2>
              <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                <button
                  onClick={handleResetPassword}
                  className="px-4 py-3 bg-yellow-600 text-white rounded-lg hover:bg-yellow-700 transition-all"
                >
                  Send Password Reset
                </button>
                {!user.isUserVerified && (
                  <button
                    onClick={handleResendVerification}
                    className="px-4 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition-all"
                  >
                    Resend Verification
                  </button>
                )}
                <button
                  onClick={handleLogoutAllSessions}
                  className="px-4 py-3 bg-red-600 text-white rounded-lg hover:bg-red-700 transition-all"
                >
                  Logout All Devices
                </button>
              </div>
            </div>
          </div>
        )}

        {activeTab === 'sessions' && (
          <div className="bg-white shadow rounded-lg p-6">
            <div className="flex justify-between items-center mb-4">
              <h2 className="text-xl font-bold">User Sessions</h2>
              {sessions.filter(s => !s.isLoggedOut).length > 0 && (
                <button
                  onClick={handleLogoutAllSessions}
                  className="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700"
                >
                  Logout All Sessions
                </button>
              )}
            </div>

            {sessions.length === 0 ? (
              <p className="text-gray-500">No sessions found</p>
            ) : (
              <div className="space-y-4">
                {sessions.map((session) => (
                  <div
                    key={session.uuid}
                    className={`border rounded-lg p-4 ${
                      session.isLoggedOut ? 'bg-gray-50 border-gray-300' : 'bg-green-50 border-green-300'
                    }`}
                  >
                    <div className="flex justify-between items-start">
                      <div className="flex-1">
                        <div className="flex items-center gap-2 mb-3">
                          <span
                            className={`px-2 py-1 text-xs rounded-full ${
                              session.isLoggedOut
                                ? 'bg-gray-200 text-gray-700'
                                : 'bg-green-200 text-green-700'
                            }`}
                          >
                            {session.isLoggedOut ? 'Logged Out' : 'Active'}
                          </span>
                          <span className="text-xs text-gray-500">
                            Session ID: {session.uuid.substring(0, 8)}...
                          </span>
                        </div>

                        {/* Device Information */}
                        <div className="grid grid-cols-2 gap-3 mb-2">
                          {session.deviceType && (
                            <div>
                              <span className="text-xs font-semibold text-gray-600">Device:</span>
                              <span className="text-sm text-gray-900 ml-2 capitalize">{session.deviceType}</span>
                            </div>
                          )}
                          {session.browser && (
                            <div>
                              <span className="text-xs font-semibold text-gray-600">Browser:</span>
                              <span className="text-sm text-gray-900 ml-2">{session.browser}</span>
                            </div>
                          )}
                          {session.os && (
                            <div>
                              <span className="text-xs font-semibold text-gray-600">OS:</span>
                              <span className="text-sm text-gray-900 ml-2">{session.os}</span>
                            </div>
                          )}
                          {session.ipAddress && (
                            <div>
                              <span className="text-xs font-semibold text-gray-600">IP:</span>
                              <span className="text-sm text-gray-900 ml-2">{session.ipAddress}</span>
                            </div>
                          )}
                        </div>

                        <div className="border-t pt-2 mt-2">
                          <p className="text-sm text-gray-700">
                            <strong>Login Time:</strong> {new Date(session.loginTime).toLocaleString()}
                          </p>
                          <p className="text-xs text-gray-500 mt-1">
                            Created: {new Date(session.createdAt).toLocaleString()}
                          </p>
                        </div>
                      </div>
                      {!session.isLoggedOut && (
                        <button
                          onClick={() => handleLogoutSession(session.uuid)}
                          className="px-3 py-1 text-sm bg-red-600 text-white rounded hover:bg-red-700"
                        >
                          Force Logout
                        </button>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {activeTab === 'activity' && (
          <div className="bg-white shadow rounded-lg p-6">
            <h2 className="text-xl font-bold mb-4">Activity History</h2>

            {activities.length === 0 ? (
              <p className="text-gray-500">No activity found</p>
            ) : (
              <div className="space-y-4">
                {activities.map((activity) => (
                  <div key={activity.uuid} className="border-l-4 border-blue-500 pl-4 py-2">
                    <div className="flex justify-between items-start">
                      <div>
                        <span className="text-sm font-semibold text-gray-900">
                          {activity.activityType.replace(/_/g, ' ')}
                        </span>
                        {activity.description && (
                          <p className="text-sm text-gray-600 mt-1">{activity.description}</p>
                        )}
                        {activity.ipAddress && (
                          <p className="text-xs text-gray-500 mt-1">IP: {activity.ipAddress}</p>
                        )}
                      </div>
                      <span className="text-xs text-gray-500">
                        {new Date(activity.createdAt).toLocaleString()}
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}
      </div>
    </Layout>
  );
}
