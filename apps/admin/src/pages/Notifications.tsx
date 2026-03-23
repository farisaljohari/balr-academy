import { useEffect, useState } from 'react';
import Layout from '../components/Layout';
import { notificationsApi, adminApi } from '../lib/api';
import type { AdminNotification, NotificationSetting, NotificationStats, UserDetail, MotivationContent, MotivationStats, MotivationLog } from '../lib/api';
import { toast } from 'react-toastify';

export default function Notifications() {
  const [notifications, setNotifications] = useState<AdminNotification[]>([]);
  const [settings, setSettings] = useState<NotificationSetting[]>([]);
  const [stats, setStats] = useState<NotificationStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [typeFilter, setTypeFilter] = useState('all');
  const [statusFilter, setStatusFilter] = useState('all');
  const [userFilter, setUserFilter] = useState('all');
  const [activeTab, setActiveTab] = useState('plan');
  const [deleting, setDeleting] = useState<string | null>(null);
  const [dispatching, setDispatching] = useState<string | null>(null);
  const [openMenuId, setOpenMenuId] = useState<string | null>(null);

  // Send notification state
  const [sendTitle, setSendTitle] = useState('');
  const [sendBody, setSendBody] = useState('');
  const [sendTarget, setSendTarget] = useState<'all' | 'specific'>('all');
  const [users, setUsers] = useState<UserDetail[]>([]);
  const [selectedUserIds, setSelectedUserIds] = useState<string[]>([]);
  const [userSearch, setUserSearch] = useState('');
  const [sending, setSending] = useState(false);
  const [loadingUsers, setLoadingUsers] = useState(false);
  const [deviceTokenMap, setDeviceTokenMap] = useState<Record<string, number>>({});
  const [expandedUserId, setExpandedUserId] = useState<string | null>(null);
  const [userDevices, setUserDevices] = useState<
    Array<{ uuid: string; token: string; platform: string; isActive: boolean; createdAt: string; updatedAt: string }>
  >([]);
  const [loadingDevices, setLoadingDevices] = useState(false);
  const [tzSearch, setTzSearch] = useState('');
  const [tzDropdownOpen, setTzDropdownOpen] = useState(false);

  // Motivation state
  const [inactivityContent, setInactivityContent] = useState<MotivationContent[]>([]);
  const [periodicContent, setPeriodicContent] = useState<MotivationContent[]>([]);
  const [motivationStats, setMotivationStats] = useState<MotivationStats | null>(null);
  const [inactivityPage, setInactivityPage] = useState(1);
  const [inactivityTotalPages, setInactivityTotalPages] = useState(1);
  const [periodicPage, setPeriodicPage] = useState(1);
  const [periodicTotalPages, setPeriodicTotalPages] = useState(1);
  const [loadingMotivation, setLoadingMotivation] = useState(false);
  const [motivationForm, setMotivationForm] = useState({ title: '', body: '' });
  const [editingMotivationId, setEditingMotivationId] = useState<string | null>(null);
  const [motivationFormRuleType, setMotivationFormRuleType] = useState<'inactivity' | 'periodic'>('inactivity');
  const [showMotivationForm, setShowMotivationForm] = useState(false);
  const [savingMotivation, setSavingMotivation] = useState(false);
  const [deletingMotivation, setDeletingMotivation] = useState<string | null>(null);

  // Sent history state
  const [motivationLogs, setMotivationLogs] = useState<MotivationLog[]>([]);
  const [logsPage, setLogsPage] = useState(1);
  const [logsTotalPages, setLogsTotalPages] = useState(1);
  const [logsTotal, setLogsTotal] = useState(0);
  const [loadingLogs, setLoadingLogs] = useState(false);
  const [logsRuleFilter, setLogsRuleFilter] = useState<'all' | 'inactivity' | 'periodic'>('all');

  // Reference detail modal
  const [refModal, setRefModal] = useState<{ open: boolean; loading: boolean; notificationId: string | null; data: any }>({
    open: false,
    loading: false,
    notificationId: null,
    data: null,
  });

  useEffect(() => {
    loadData();
    loadUsers();
  }, []);

  useEffect(() => {
    loadNotifications();
  }, [page, typeFilter, statusFilter, userFilter]);

  useEffect(() => {
    if (activeTab === 'send' && users.length === 0) {
      loadUsers();
    }
  }, [activeTab]);

  const loadData = async () => {
    try {
      const [settingsRes, statsRes] = await Promise.all([
        notificationsApi.getSettings(),
        notificationsApi.getStats(),
      ]);
      setSettings(settingsRes.data.data);
      setStats(statsRes.data.data);
    } catch (error) {
      console.error('Failed to load notification data:', error);
    }
  };

  const loadNotifications = async () => {
    setLoading(true);
    try {
      const params: Record<string, any> = { page, limit: 20 };
      if (typeFilter !== 'all') params.type = typeFilter;
      if (statusFilter !== 'all') params.status = statusFilter;
      if (userFilter !== 'all') params.userId = userFilter;

      const response = await notificationsApi.getAll(params);
      setNotifications(response.data.data);
      setTotalPages(response.data.pagination.totalPages);
    } catch (error) {
      console.error('Failed to load notifications:', error);
      toast.error('Failed to load notifications');
    } finally {
      setLoading(false);
    }
  };

  const handleDeleteNotification = async (id: string) => {
    if (!confirm('Are you sure you want to delete this notification?')) return;
    setDeleting(id);
    try {
      await notificationsApi.deleteNotification(id);
      setNotifications((prev) =>
        prev.map((n) => (n.uuid === id ? { ...n, isCancelled: true } : n))
      );
      toast.success('Notification cancelled');
      loadData(); // Refresh stats
    } catch (error) {
      console.error('Failed to delete notification:', error);
      toast.error('Failed to delete notification');
    } finally {
      setDeleting(null);
    }
  };

  const handleDispatchNotification = async (id: string) => {
    setDispatching(id);
    try {
      await notificationsApi.dispatchNotification(id);
      setNotifications((prev) =>
        prev.map((n) => (n.uuid === id ? { ...n, isSent: true, sentAt: new Date().toISOString() } : n))
      );
      toast.success('Notification sent successfully');
      loadData();
    } catch (error: any) {
      console.error('Failed to dispatch notification:', error);
      toast.error(error.response?.data?.message || 'Failed to send notification');
    } finally {
      setDispatching(null);
    }
  };

  const handleViewReference = async (notificationId: string) => {
    setRefModal({ open: true, loading: true, notificationId, data: null });
    try {
      const response = await notificationsApi.getNotificationReference(notificationId);
      setRefModal((prev) => ({ ...prev, loading: false, data: response.data.data }));
    } catch (error) {
      console.error('Failed to load reference:', error);
      toast.error('Failed to load details');
      setRefModal({ open: false, loading: false, notificationId: null, data: null });
    }
  };

  const loadUsers = async () => {
    setLoadingUsers(true);
    try {
      const [usersRes, tokensRes] = await Promise.all([
        adminApi.getUsers({ limit: 1000 }),
        notificationsApi.getUsersWithTokens(),
      ]);
      setUsers(usersRes.data.data.filter((u) => u.role !== 'SUPER_ADMIN'));
      const tokenMap: Record<string, number> = {};
      for (const entry of tokensRes.data.data) {
        tokenMap[entry.userId] = Number(entry.tokenCount);
      }
      setDeviceTokenMap(tokenMap);
    } catch (error) {
      console.error('Failed to load users:', error);
    } finally {
      setLoadingUsers(false);
    }
  };

  const toggleDeviceDetails = async (userId: string) => {
    if (expandedUserId === userId) {
      setExpandedUserId(null);
      setUserDevices([]);
      return;
    }
    setExpandedUserId(userId);
    setLoadingDevices(true);
    try {
      const response = await notificationsApi.getUserDevices(userId);
      setUserDevices(response.data.data);
    } catch (error) {
      console.error('Failed to load devices:', error);
      setUserDevices([]);
    } finally {
      setLoadingDevices(false);
    }
  };

  const getSetting = (key: string) => {
    return settings.find((s) => s.key === key)?.value || '';
  };

  const updateSetting = async (key: string, value: string) => {
    try {
      await notificationsApi.updateSetting({ key, value });
      setSettings((prev) => {
        const exists = prev.some((s) => s.key === key);
        if (exists) {
          return prev.map((s) => (s.key === key ? { ...s, value } : s));
        }
        return [...prev, { uuid: '', key, value }];
      });
      toast.success('Setting updated');
    } catch (error) {
      console.error('Failed to update setting:', error);
      toast.error('Failed to update setting');
    }
  };

  // ─── Motivation Functions ───

  const loadMotivationContent = async () => {
    setLoadingMotivation(true);
    try {
      const [inactivityRes, periodicRes, statsRes] = await Promise.all([
        notificationsApi.getMotivationContent({ page: inactivityPage, limit: 20, ruleType: 'inactivity' }),
        notificationsApi.getMotivationContent({ page: periodicPage, limit: 20, ruleType: 'periodic' }),
        notificationsApi.getMotivationStats(),
      ]);
      setInactivityContent(inactivityRes.data.data);
      setInactivityTotalPages(inactivityRes.data.pagination.totalPages);
      setPeriodicContent(periodicRes.data.data);
      setPeriodicTotalPages(periodicRes.data.pagination.totalPages);
      setMotivationStats(statsRes.data.data);
    } catch (error) {
      console.error('Failed to load motivation content:', error);
      toast.error('Failed to load motivation content');
    } finally {
      setLoadingMotivation(false);
    }
  };

  const loadMotivationLogs = async () => {
    setLoadingLogs(true);
    try {
      const params: Record<string, any> = { page: logsPage, limit: 15 };
      if (logsRuleFilter !== 'all') params.ruleType = logsRuleFilter;
      const res = await notificationsApi.getMotivationLogs(params);
      setMotivationLogs(res.data.data);
      setLogsTotalPages(res.data.pagination.totalPages);
      setLogsTotal(res.data.pagination.total);
    } catch (error) {
      console.error('Failed to load motivation logs:', error);
    } finally {
      setLoadingLogs(false);
    }
  };

  useEffect(() => {
    if (activeTab === 'motivation') {
      loadMotivationContent();
      loadMotivationLogs();
    }
  }, [activeTab, inactivityPage, periodicPage]);

  useEffect(() => {
    if (activeTab === 'motivation') {
      loadMotivationLogs();
    }
  }, [logsPage, logsRuleFilter]);

  const handleSaveMotivation = async () => {
    if (!motivationForm.title.trim() || !motivationForm.body.trim()) {
      toast.error('Please fill in both title and body');
      return;
    }
    setSavingMotivation(true);
    try {
      if (editingMotivationId) {
        await notificationsApi.updateMotivationContent(editingMotivationId, motivationForm);
        toast.success('Motivation content updated');
      } else {
        await notificationsApi.createMotivationContent({ ...motivationForm, ruleType: motivationFormRuleType });
        toast.success('Motivation content created');
      }
      setMotivationForm({ title: '', body: '' });
      setEditingMotivationId(null);
      setShowMotivationForm(false);
      loadMotivationContent();
    } catch (error) {
      console.error('Failed to save motivation content:', error);
      toast.error('Failed to save motivation content');
    } finally {
      setSavingMotivation(false);
    }
  };

  const handleDeleteMotivation = async (id: string) => {
    if (!confirm('Are you sure you want to delete this motivation content?')) return;
    setDeletingMotivation(id);
    try {
      await notificationsApi.deleteMotivationContent(id);
      toast.success('Motivation content deleted');
      loadMotivationContent();
    } catch (error) {
      console.error('Failed to delete motivation content:', error);
      toast.error('Failed to delete motivation content');
    } finally {
      setDeletingMotivation(null);
    }
  };

  const handleToggleMotivationActive = async (item: MotivationContent) => {
    try {
      await notificationsApi.updateMotivationContent(item.uuid, { isActive: !item.isActive });
      const updater = (prev: MotivationContent[]) =>
        prev.map((c) => (c.uuid === item.uuid ? { ...c, isActive: !item.isActive } : c));
      if (item.ruleType === 'inactivity') {
        setInactivityContent(updater);
      } else {
        setPeriodicContent(updater);
      }
      toast.success(item.isActive ? 'Content deactivated' : 'Content activated');
    } catch (error) {
      console.error('Failed to toggle motivation content:', error);
      toast.error('Failed to update motivation content');
    }
  };

  const handleSendNotification = async () => {
    if (!sendTitle.trim() || !sendBody.trim()) {
      toast.error('Please fill in both title and body');
      return;
    }

    if (sendTarget === 'specific' && selectedUserIds.length === 0) {
      toast.error('Please select at least one user');
      return;
    }

    setSending(true);
    try {
      const payload: { title: string; body: string; userIds?: string[] } = {
        title: sendTitle.trim(),
        body: sendBody.trim(),
      };

      if (sendTarget === 'specific') {
        payload.userIds = selectedUserIds;
      }

      const response = await notificationsApi.sendNotification(payload);
      const { sentCount } = response.data.data;
      toast.success(`Notification sent to ${sentCount} user(s)`);

      // Reset form
      setSendTitle('');
      setSendBody('');
      setSelectedUserIds([]);
      setSendTarget('all');

      // Refresh stats and list
      loadData();
      loadNotifications();
    } catch (error) {
      console.error('Failed to send notification:', error);
      toast.error('Failed to send notification');
    } finally {
      setSending(false);
    }
  };

  const toggleUserSelection = (userId: string) => {
    setSelectedUserIds((prev) =>
      prev.includes(userId)
        ? prev.filter((id) => id !== userId)
        : [...prev, userId]
    );
  };

  const selectAllFilteredUsers = () => {
    const filtered = getFilteredUsers();
    const allSelected = filtered.every((u) => selectedUserIds.includes(u.uuid));
    if (allSelected) {
      setSelectedUserIds((prev) =>
        prev.filter((id) => !filtered.some((u) => u.uuid === id))
      );
    } else {
      const newIds = filtered
        .map((u) => u.uuid)
        .filter((id) => !selectedUserIds.includes(id));
      setSelectedUserIds((prev) => [...prev, ...newIds]);
    }
  };

  const getFilteredUsers = () => {
    if (!userSearch.trim()) return users;
    const search = userSearch.toLowerCase();
    return users.filter(
      (u) =>
        u.fullName?.toLowerCase().includes(search) ||
        u.email?.toLowerCase().includes(search)
    );
  };

  const getTypeBadge = (type: string) => {
    switch (type) {
      case 'training_day_reminder':
        return (
          <span className="px-2 py-1 text-xs font-medium rounded-full bg-amber-100 text-amber-800">
            Training
          </span>
        );
      case 'event_reminder':
        return (
          <span className="px-2 py-1 text-xs font-medium rounded-full bg-blue-100 text-blue-800">
            Event
          </span>
        );
      case 'manual':
        return (
          <span className="px-2 py-1 text-xs font-medium rounded-full bg-purple-100 text-purple-800">
            Manual
          </span>
        );
      default:
        return (
          <span className="px-2 py-1 text-xs font-medium rounded-full bg-gray-100 text-gray-800">
            {type}
          </span>
        );
    }
  };

  const getStatusBadge = (isSent: boolean) => {
    return isSent ? (
      <span className="px-2 py-1 text-xs font-medium rounded-full bg-green-100 text-green-800">
        Sent
      </span>
    ) : (
      <span className="px-2 py-1 text-xs font-medium rounded-full bg-yellow-100 text-yellow-800">
        Pending
      </span>
    );
  };

  const formatDate = (dateStr: string) => {
    return new Date(dateStr).toLocaleString('en-US', {
      month: 'short',
      day: 'numeric',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  const filteredUsers = getFilteredUsers();

  return (
    <Layout>
      <div className="p-4 sm:p-6 lg:p-8">
        {/* Header */}
        <div className="mb-6 sm:mb-8">
          <h1 className="text-2xl sm:text-3xl font-bold text-gray-900">Notifications</h1>
          <p className="text-sm sm:text-base text-gray-600 mt-1">
            Manage push notification reminders and settings
          </p>
        </div>

        {/* Stats */}
        {stats && (
          <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3 sm:gap-4 mb-6 sm:mb-8">
            <div className="bg-white rounded-xl p-3 sm:p-5 shadow-sm border border-gray-100">
              <p className="text-xs sm:text-sm text-gray-500">Total</p>
              <p className="text-xl sm:text-2xl font-bold text-gray-900 mt-1">
                {stats.total}
              </p>
            </div>
            <div className="bg-white rounded-xl p-3 sm:p-5 shadow-sm border border-gray-100">
              <p className="text-xs sm:text-sm text-gray-500">Sent</p>
              <p className="text-xl sm:text-2xl font-bold text-green-600 mt-1">
                {stats.sent}
              </p>
            </div>
            <div className="bg-white rounded-xl p-3 sm:p-5 shadow-sm border border-gray-100">
              <p className="text-xs sm:text-sm text-gray-500">Pending</p>
              <p className="text-xl sm:text-2xl font-bold text-yellow-600 mt-1">
                {stats.pending}
              </p>
            </div>
            <div className="bg-white rounded-xl p-3 sm:p-5 shadow-sm border border-gray-100">
              <p className="text-xs sm:text-sm text-gray-500">Training Reminders</p>
              <p className="text-xl sm:text-2xl font-bold text-amber-600 mt-1">
                {stats.trainingReminders}
              </p>
            </div>
            <div className="bg-white rounded-xl p-3 sm:p-5 shadow-sm border border-gray-100 col-span-2 sm:col-span-1">
              <p className="text-xs sm:text-sm text-gray-500">Event Reminders</p>
              <p className="text-xl sm:text-2xl font-bold text-blue-600 mt-1">
                {stats.eventReminders}
              </p>
            </div>
          </div>
        )}

        {/* Tabs */}
        <div className="flex overflow-x-auto border-b border-gray-200 mb-4 sm:mb-6 -mx-4 sm:mx-0 px-4 sm:px-0 scrollbar-hide">
          <button
            onClick={() => setActiveTab('plan')}
            className={`px-3 sm:px-6 py-2.5 sm:py-3 text-xs sm:text-sm font-medium border-b-2 transition-colors whitespace-nowrap ${
              activeTab === 'plan'
                ? 'border-amber-500 text-amber-600'
                : 'border-transparent text-gray-500 hover:text-gray-700'
            }`}
          >
            Plan
          </button>
          <button
            onClick={() => setActiveTab('send')}
            className={`px-3 sm:px-6 py-2.5 sm:py-3 text-xs sm:text-sm font-medium border-b-2 transition-colors whitespace-nowrap ${
              activeTab === 'send'
                ? 'border-amber-500 text-amber-600'
                : 'border-transparent text-gray-500 hover:text-gray-700'
            }`}
          >
            Send
          </button>
          <button
            onClick={() => setActiveTab('settings')}
            className={`px-3 sm:px-6 py-2.5 sm:py-3 text-xs sm:text-sm font-medium border-b-2 transition-colors whitespace-nowrap ${
              activeTab === 'settings'
                ? 'border-amber-500 text-amber-600'
                : 'border-transparent text-gray-500 hover:text-gray-700'
            }`}
          >
            Settings
          </button>
          <button
            onClick={() => setActiveTab('motivation')}
            className={`px-3 sm:px-6 py-2.5 sm:py-3 text-xs sm:text-sm font-medium border-b-2 transition-colors whitespace-nowrap ${
              activeTab === 'motivation'
                ? 'border-amber-500 text-amber-600'
                : 'border-transparent text-gray-500 hover:text-gray-700'
            }`}
          >
            Motivation
          </button>
        </div>

        {/* Plan Notifications Tab */}
        {activeTab === 'plan' && (
          <>
            {/* Filters */}
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 sm:gap-4 mb-4 sm:mb-6">
              <select
                value={userFilter}
                onChange={(e) => {
                  setUserFilter(e.target.value);
                  setPage(1);
                }}
                className="w-full px-3 sm:px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
              >
                <option value="all">All Users</option>
                {users.map((u) => (
                  <option key={u.uuid} value={u.uuid}>
                    {u.fullName || u.email}
                  </option>
                ))}
              </select>
              <select
                value={typeFilter}
                onChange={(e) => {
                  setTypeFilter(e.target.value);
                  setPage(1);
                }}
                className="w-full px-3 sm:px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
              >
                <option value="all">All Types</option>
                <option value="training_day_reminder">Training Reminders</option>
                <option value="event_reminder">Event Reminders</option>
                <option value="manual">Manual</option>
              </select>
              <select
                value={statusFilter}
                onChange={(e) => {
                  setStatusFilter(e.target.value);
                  setPage(1);
                }}
                className="w-full px-3 sm:px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
              >
                <option value="all">All Status</option>
                <option value="sent">Sent</option>
                <option value="pending">Pending</option>
                <option value="cancelled">Cancelled</option>
              </select>
            </div>

            {/* Table */}
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
              {loading ? (
                <div className="flex justify-center items-center py-20">
                  <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-amber-500" />
                </div>
              ) : notifications.length === 0 ? (
                <div className="text-center py-20 text-gray-500">
                  No notifications found
                </div>
              ) : (
                <div className="overflow-x-auto -mx-0">
                  <table className="w-full text-sm min-w-[700px]">
                    <thead className="bg-gray-50 border-b border-gray-100">
                      <tr>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          User
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Notification
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Type
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Delivery
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Read
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Cancelled
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Scheduled
                        </th>
                        <th className="text-left px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Sent
                        </th>
                        <th className="text-right px-3 py-2.5 text-xs font-medium text-gray-500 uppercase">
                          Actions
                        </th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-gray-100">
                      {notifications.map((n: any) => (
                        <tr key={n.uuid} className={`hover:bg-gray-50 ${n.isCancelled ? 'opacity-60' : ''}`}>
                          <td className="px-3 py-3">
                            <div>
                              <p className="text-sm font-medium text-gray-900 truncate max-w-[120px]">
                                {n.userFullName || 'Unknown'}
                              </p>
                              <p className="text-xs text-gray-400 truncate max-w-[120px]">
                                {n.userEmail || n.userId?.slice(0, 8)}
                              </p>
                            </div>
                          </td>
                          <td className="px-3 py-3 max-w-[180px]">
                            <p className="text-sm font-medium text-gray-900 truncate">
                              {n.title}
                            </p>
                            <p className="text-xs text-gray-500 truncate">
                              {n.body}
                            </p>
                          </td>
                          <td className="px-3 py-3">{getTypeBadge(n.type)}</td>
                          <td className="px-3 py-3">
                            {getStatusBadge(n.isSent)}
                          </td>
                          <td className="px-3 py-3">
                            {n.isRead ? (
                              <span className="px-2 py-0.5 text-xs font-medium rounded-full bg-gray-100 text-gray-500">
                                Read
                              </span>
                            ) : (
                              <span className="px-2 py-0.5 text-xs font-medium rounded-full bg-blue-100 text-blue-700">
                                Unread
                              </span>
                            )}
                          </td>
                          <td className="px-3 py-3">
                            {n.isCancelled ? (
                              <span className="px-2 py-0.5 text-xs font-medium rounded-full bg-red-100 text-red-700">
                                Yes
                              </span>
                            ) : (
                              <span className="text-xs text-gray-400">No</span>
                            )}
                          </td>
                          <td className="px-3 py-3 text-xs text-gray-500 whitespace-nowrap">
                            {formatDate(n.scheduledAt)}
                          </td>
                          <td className="px-3 py-3 text-xs text-gray-500 whitespace-nowrap">
                            {n.sentAt ? formatDate(n.sentAt) : '\u2014'}
                          </td>
                          <td className="px-3 py-3 text-right">
                            <div className="relative">
                              <button
                                type="button"
                                onClick={() => setOpenMenuId(openMenuId === n.uuid ? null : n.uuid)}
                                className="inline-flex items-center p-1.5 text-gray-400 hover:text-gray-600 rounded-lg hover:bg-gray-100 transition-colors"
                                title="Actions"
                              >
                                <svg className="w-4 h-4" fill="currentColor" viewBox="0 0 24 24">
                                  <circle cx="12" cy="5" r="2" />
                                  <circle cx="12" cy="12" r="2" />
                                  <circle cx="12" cy="19" r="2" />
                                </svg>
                              </button>
                              {openMenuId === n.uuid && (
                                <>
                                  <div className="fixed inset-0 z-10" onClick={() => setOpenMenuId(null)} />
                                  <div className="absolute right-0 top-full mt-1 z-20 w-40 bg-white rounded-lg shadow-lg border border-gray-200 py-1">
                                    {n.referenceType && (
                                      <button
                                        type="button"
                                        onClick={() => {
                                          setOpenMenuId(null);
                                          handleViewReference(n.uuid);
                                        }}
                                        className="w-full flex items-center gap-2 px-3 py-2 text-sm text-gray-700 hover:bg-gray-50"
                                      >
                                        <svg className="w-4 h-4 text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
                                        </svg>
                                        View Details
                                      </button>
                                    )}
                                    {!n.isSent && !n.isCancelled && (
                                      <button
                                        type="button"
                                        onClick={() => {
                                          setOpenMenuId(null);
                                          handleDispatchNotification(n.uuid);
                                        }}
                                        disabled={dispatching === n.uuid}
                                        className="w-full flex items-center gap-2 px-3 py-2 text-sm text-green-600 hover:bg-green-50 disabled:opacity-50"
                                      >
                                        {dispatching === n.uuid ? (
                                          <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-green-500" />
                                        ) : (
                                          <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8" />
                                          </svg>
                                        )}
                                        Send Now
                                      </button>
                                    )}
                                    {!n.isCancelled && (
                                      <button
                                        type="button"
                                        onClick={() => {
                                          setOpenMenuId(null);
                                          handleDeleteNotification(n.uuid);
                                        }}
                                        disabled={deleting === n.uuid}
                                        className="w-full flex items-center gap-2 px-3 py-2 text-sm text-red-600 hover:bg-red-50 disabled:opacity-50"
                                      >
                                        {deleting === n.uuid ? (
                                          <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-red-500" />
                                        ) : (
                                          <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" />
                                          </svg>
                                        )}
                                        Cancel
                                      </button>
                                    )}
                                  </div>
                                </>
                              )}
                            </div>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}

              {/* Pagination */}
              {totalPages > 1 && (
                <div className="flex items-center justify-between px-3 sm:px-6 py-3 sm:py-4 border-t border-gray-100">
                  <button
                    onClick={() => setPage((p) => Math.max(1, p - 1))}
                    disabled={page === 1}
                    className="px-3 sm:px-4 py-1.5 sm:py-2 text-xs sm:text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    Prev
                  </button>
                  <span className="text-xs sm:text-sm text-gray-600">
                    {page} / {totalPages}
                  </span>
                  <button
                    onClick={() =>
                      setPage((p) => Math.min(totalPages, p + 1))
                    }
                    disabled={page === totalPages}
                    className="px-3 sm:px-4 py-1.5 sm:py-2 text-xs sm:text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed"
                  >
                    Next
                  </button>
                </div>
              )}
            </div>
          </>
        )}

        {/* Send Notification Tab */}
        {activeTab === 'send' && (
          <div className="max-w-2xl">
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6">
              <h3 className="text-base sm:text-lg font-semibold text-gray-900 mb-4 sm:mb-6">
                Send Push Notification
              </h3>

              {/* Title */}
              <div className="mb-4">
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Title
                </label>
                <input
                  type="text"
                  value={sendTitle}
                  onChange={(e) => setSendTitle(e.target.value)}
                  placeholder="Notification title..."
                  className="w-full px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
                />
              </div>

              {/* Body */}
              <div className="mb-6">
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Body
                </label>
                <textarea
                  value={sendBody}
                  onChange={(e) => setSendBody(e.target.value)}
                  placeholder="Notification message..."
                  rows={4}
                  className="w-full px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500 resize-none"
                />
              </div>

              {/* Target */}
              <div className="mb-6">
                <label className="block text-sm font-medium text-gray-700 mb-3">
                  Send to
                </label>
                <div className="flex flex-col sm:flex-row gap-3 sm:gap-4 mb-4">
                  <label className="flex items-center gap-2 cursor-pointer">
                    <input
                      type="radio"
                      name="target"
                      checked={sendTarget === 'all'}
                      onChange={() => {
                        setSendTarget('all');
                        setSelectedUserIds([]);
                      }}
                      className="text-amber-500 focus:ring-amber-500"
                    />
                    <span className="text-sm text-gray-700">
                      All users with active devices
                    </span>
                  </label>
                  <label className="flex items-center gap-2 cursor-pointer">
                    <input
                      type="radio"
                      name="target"
                      checked={sendTarget === 'specific'}
                      onChange={() => setSendTarget('specific')}
                      className="text-amber-500 focus:ring-amber-500"
                    />
                    <span className="text-sm text-gray-700">
                      Specific users
                    </span>
                  </label>
                </div>

                {/* User selection */}
                {sendTarget === 'specific' && (
                  <div className="border border-gray-200 rounded-lg overflow-hidden">
                    {/* Search */}
                    <div className="p-2 sm:p-3 border-b border-gray-100 bg-gray-50">
                      <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-2 sm:gap-3">
                        <input
                          type="text"
                          value={userSearch}
                          onChange={(e) => setUserSearch(e.target.value)}
                          placeholder="Search users..."
                          className="flex-1 px-3 py-1.5 border border-gray-200 rounded-md text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
                        />
                        <button
                          onClick={selectAllFilteredUsers}
                          className="px-3 py-1.5 text-xs font-medium text-amber-600 hover:text-amber-700 border border-amber-200 rounded-md hover:bg-amber-50 shrink-0"
                        >
                          {filteredUsers.every((u) =>
                            selectedUserIds.includes(u.uuid)
                          )
                            ? 'Deselect All'
                            : 'Select All'}
                        </button>
                      </div>
                      {selectedUserIds.length > 0 && (
                        <p className="text-xs text-amber-600 mt-2">
                          {selectedUserIds.length} user(s) selected &middot;{' '}
                          {selectedUserIds.reduce(
                            (sum, id) => sum + (deviceTokenMap[id] || 0),
                            0
                          )}{' '}
                          device(s) will receive the notification
                        </p>
                      )}
                    </div>

                    {/* User list */}
                    <div className="max-h-80 overflow-y-auto">
                      {loadingUsers ? (
                        <div className="flex justify-center items-center py-10">
                          <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-amber-500" />
                        </div>
                      ) : filteredUsers.length === 0 ? (
                        <div className="text-center py-8 text-gray-400 text-sm">
                          No users found
                        </div>
                      ) : (
                        filteredUsers.map((user) => (
                          <div key={user.uuid} className="border-b border-gray-50 last:border-0">
                            <div
                              className={`flex items-center gap-3 px-4 py-3 cursor-pointer hover:bg-gray-50 ${
                                selectedUserIds.includes(user.uuid)
                                  ? 'bg-amber-50'
                                  : ''
                              }`}
                            >
                              <input
                                type="checkbox"
                                checked={selectedUserIds.includes(user.uuid)}
                                onChange={() => toggleUserSelection(user.uuid)}
                                aria-label={`Select ${user.fullName || user.email}`}
                                className="rounded text-amber-500 focus:ring-amber-500"
                              />
                              <div className="flex-1 min-w-0">
                                <p className="text-sm font-medium text-gray-900 truncate">
                                  {user.fullName || 'No name'}
                                </p>
                                <p className="text-xs text-gray-500 truncate">
                                  {user.email}
                                </p>
                              </div>
                              {deviceTokenMap[user.uuid] ? (
                                <button
                                  type="button"
                                  onClick={(e) => {
                                    e.stopPropagation();
                                    toggleDeviceDetails(user.uuid);
                                  }}
                                  className="inline-flex items-center gap-1 px-2 py-0.5 text-xs font-medium rounded-full bg-green-100 text-green-700 hover:bg-green-200 transition-colors"
                                >
                                  <svg className="w-3 h-3" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M12 18h.01M8 21h8a2 2 0 002-2V5a2 2 0 00-2-2H8a2 2 0 00-2 2v14a2 2 0 002 2z" />
                                  </svg>
                                  {deviceTokenMap[user.uuid]} device{deviceTokenMap[user.uuid] > 1 ? 's' : ''}
                                  <svg
                                    className={`w-3 h-3 transition-transform ${expandedUserId === user.uuid ? 'rotate-180' : ''}`}
                                    fill="none"
                                    viewBox="0 0 24 24"
                                    stroke="currentColor"
                                  >
                                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                                  </svg>
                                </button>
                              ) : (
                                <span className="inline-flex items-center px-2 py-0.5 text-xs font-medium rounded-full bg-gray-100 text-gray-400">
                                  No devices
                                </span>
                              )}
                            </div>

                            {/* Expanded device details */}
                            {expandedUserId === user.uuid && (
                              <div className="px-4 pb-3 pl-11 bg-gray-50">
                                {loadingDevices ? (
                                  <div className="flex items-center gap-2 py-2 text-xs text-gray-400">
                                    <div className="animate-spin rounded-full h-3 w-3 border-b-2 border-amber-500" />
                                    Loading devices...
                                  </div>
                                ) : userDevices.length === 0 ? (
                                  <p className="text-xs text-gray-400 py-2">No device details available</p>
                                ) : (
                                  <div className="space-y-2">
                                    {userDevices.map((device) => (
                                      <div
                                        key={device.uuid}
                                        className="flex items-center gap-3 bg-white rounded-lg px-3 py-2 border border-gray-100"
                                      >
                                        {/* Platform icon */}
                                        {device.platform === 'ios' ? (
                                          <svg className="w-4 h-4 text-gray-600 flex-shrink-0" viewBox="0 0 24 24" fill="currentColor">
                                            <path d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.8-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M13 3.5c.73-.83 1.94-1.46 2.94-1.5.13 1.17-.34 2.35-1.04 3.19-.69.85-1.83 1.51-2.95 1.42-.15-1.15.41-2.35 1.05-3.11z" />
                                          </svg>
                                        ) : (
                                          <svg className="w-4 h-4 text-gray-600 flex-shrink-0" viewBox="0 0 24 24" fill="currentColor">
                                            <path d="M17.523 15.34l1.654-2.866a.347.347 0 00-.127-.473.347.347 0 00-.473.127l-1.675 2.903A10.012 10.012 0 0012 13.74c-1.768 0-3.42.46-4.902 1.29L5.423 12.128a.347.347 0 00-.473-.127.347.347 0 00-.127.473L6.477 15.34C2.887 17.344.5 20.86.5 24.894h23c0-4.034-2.387-7.55-5.977-9.554zM6.33 21.174a1.063 1.063 0 110-2.126 1.063 1.063 0 010 2.126zm11.34 0a1.063 1.063 0 110-2.126 1.063 1.063 0 010 2.126z" />
                                          </svg>
                                        )}

                                        <div className="flex-1 min-w-0">
                                          <div className="flex items-center gap-2">
                                            <span className="text-xs font-medium text-gray-700 capitalize">
                                              {device.platform}
                                            </span>
                                            <span className="text-xs text-gray-400">
                                              Token: ...{device.token.slice(-12)}
                                            </span>
                                          </div>
                                          <p className="text-xs text-gray-400 mt-0.5">
                                            Registered {new Date(device.createdAt).toLocaleDateString('en-US', {
                                              month: 'short',
                                              day: 'numeric',
                                              year: 'numeric',
                                              hour: '2-digit',
                                              minute: '2-digit',
                                            })}
                                          </p>
                                        </div>
                                      </div>
                                    ))}
                                  </div>
                                )}
                              </div>
                            )}
                          </div>
                        ))
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* Send button */}
              <button
                onClick={handleSendNotification}
                disabled={sending || !sendTitle.trim() || !sendBody.trim()}
                className="w-full px-6 py-3 bg-amber-500 text-white font-medium rounded-lg hover:bg-amber-600 disabled:opacity-50 disabled:cursor-not-allowed transition-colors flex items-center justify-center gap-2"
              >
                {sending ? (
                  <>
                    <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white" />
                    Sending...
                  </>
                ) : (
                  <>
                    <svg
                      className="w-4 h-4"
                      fill="none"
                      viewBox="0 0 24 24"
                      stroke="currentColor"
                    >
                      <path
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        strokeWidth={2}
                        d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"
                      />
                    </svg>
                    Send Notification
                  </>
                )}
              </button>
            </div>
          </div>
        )}

        {/* Settings Tab */}
        {activeTab === 'settings' && (
          <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6 max-w-lg">
            <h3 className="text-base sm:text-lg font-semibold text-gray-900 mb-4 sm:mb-6">
              Notification Settings
            </h3>

            {/* Timezone */}
            <div className="mb-6">
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Timezone
              </label>
              <p className="text-xs text-gray-500 mb-2">
                Notifications are scheduled in this timezone
              </p>
              <div className="relative">
                <input
                  type="text"
                  value={tzDropdownOpen ? tzSearch : (getSetting('notification_timezone') || 'Asia/Riyadh').replace(/_/g, ' ')}
                  onChange={(e) => {
                    setTzSearch(e.target.value);
                    setTzDropdownOpen(true);
                  }}
                  onFocus={() => {
                    setTzSearch('');
                    setTzDropdownOpen(true);
                  }}
                  onBlur={() => setTimeout(() => setTzDropdownOpen(false), 200)}
                  placeholder="Search timezone..."
                  className="w-full px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
                />
                {tzDropdownOpen && (
                  <div className="absolute z-10 w-full mt-1 bg-white border border-gray-200 rounded-lg shadow-lg max-h-60 overflow-y-auto">
                    {Intl.supportedValuesOf('timeZone')
                      .filter((tz) =>
                        tz.toLowerCase().includes(tzSearch.toLowerCase())
                      )
                      .map((tz) => (
                        <button
                          key={tz}
                          type="button"
                          onMouseDown={(e) => e.preventDefault()}
                          onClick={() => {
                            updateSetting('notification_timezone', tz);
                            setTzDropdownOpen(false);
                            setTzSearch('');
                          }}
                          className={`w-full text-left px-4 py-2 text-sm hover:bg-amber-50 ${
                            getSetting('notification_timezone') === tz
                              ? 'bg-amber-50 text-amber-700 font-medium'
                              : 'text-gray-700'
                          }`}
                        >
                          {tz.replace(/_/g, ' ')}
                        </button>
                      ))}
                  </div>
                )}
              </div>
            </div>

            {/* Default Reminder Time */}
            <div className="mb-6">
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Default Reminder Time
              </label>
              <p className="text-xs text-gray-500 mb-2">
                The time of day when session and event reminders are sent (in the timezone above)
              </p>
              <input
                type="time"
                value={getSetting('default_reminder_time') || '08:00'}
                onChange={(e) =>
                  updateSetting('default_reminder_time', e.target.value)
                }
                className="px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
              />
            </div>

            {/* Auto Reminders Toggle */}
            <div className="flex items-center justify-between">
              <div>
                <label className="block text-sm font-medium text-gray-700">
                  Auto-Reminders
                </label>
                <p className="text-xs text-gray-500 mt-1">
                  Automatically generate reminders for upcoming sessions and
                  events
                </p>
              </div>
              <button
                onClick={() =>
                  updateSetting(
                    'auto_reminders_enabled',
                    getSetting('auto_reminders_enabled') === 'true'
                      ? 'false'
                      : 'true'
                  )
                }
                className={`relative inline-flex h-6 w-11 items-center rounded-full transition-colors ${
                  getSetting('auto_reminders_enabled') === 'true'
                    ? 'bg-amber-500'
                    : 'bg-gray-300'
                }`}
              >
                <span
                  className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${
                    getSetting('auto_reminders_enabled') === 'true'
                      ? 'translate-x-6'
                      : 'translate-x-1'
                  }`}
                />
              </button>
            </div>
          </div>
        )}

        {/* Motivation Tab */}
        {activeTab === 'motivation' && (
          <>
            {/* Motivation Stats */}
            {motivationStats && (
              <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-2 sm:gap-4 mb-4 sm:mb-6">
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-3 sm:p-4 text-center">
                  <p className="text-xl sm:text-2xl font-bold text-gray-900">{motivationStats.totalContent}</p>
                  <p className="text-[10px] sm:text-xs text-gray-500 mt-1">Total Messages</p>
                </div>
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-3 sm:p-4 text-center">
                  <p className="text-xl sm:text-2xl font-bold text-green-600">{motivationStats.activeContent}</p>
                  <p className="text-[10px] sm:text-xs text-gray-500 mt-1">Active</p>
                </div>
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-3 sm:p-4 text-center">
                  <p className="text-xl sm:text-2xl font-bold text-amber-600">{motivationStats.totalSent}</p>
                  <p className="text-[10px] sm:text-xs text-gray-500 mt-1">Total Sent</p>
                </div>
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-3 sm:p-4 text-center">
                  <p className="text-xl sm:text-2xl font-bold text-blue-600">{motivationStats.inactivitySent}</p>
                  <p className="text-[10px] sm:text-xs text-gray-500 mt-1">Inactivity Sent</p>
                </div>
                <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-3 sm:p-4 text-center col-span-2 sm:col-span-1">
                  <p className="text-xl sm:text-2xl font-bold text-purple-600">{motivationStats.periodicSent}</p>
                  <p className="text-[10px] sm:text-xs text-gray-500 mt-1">Periodic Sent</p>
                </div>
              </div>
            )}

            {/* Master Toggle */}
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6 mb-4 sm:mb-6">
              <div className="flex items-center justify-between gap-3">
                <div className="min-w-0">
                  <label className="block text-sm font-medium text-gray-700">Enable Motivation Notifications</label>
                  <p className="text-xs text-gray-500 mt-1">Master switch for all motivation notifications</p>
                </div>
                <button
                  onClick={() => updateSetting('motivation_enabled', getSetting('motivation_enabled') === 'true' ? 'false' : 'true')}
                  className={`relative inline-flex h-6 w-11 items-center rounded-full transition-colors ${
                    getSetting('motivation_enabled') === 'true' ? 'bg-amber-500' : 'bg-gray-300'
                  }`}
                >
                  <span className={`inline-block h-4 w-4 transform rounded-full bg-white transition-transform ${
                    getSetting('motivation_enabled') === 'true' ? 'translate-x-6' : 'translate-x-1'
                  }`} />
                </button>
              </div>
            </div>

            {/* Add/Edit Form (shared) */}
            {showMotivationForm && (
              <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6 mb-4 sm:mb-6">
                <h4 className="text-sm font-medium text-gray-700 mb-3">
                  {editingMotivationId ? 'Edit Message' : `New ${motivationFormRuleType === 'inactivity' ? 'Inactivity' : 'Periodic'} Message`}
                </h4>
                <div className="space-y-3">
                  <input
                    type="text"
                    placeholder="Title (e.g., Time to Train!)"
                    value={motivationForm.title}
                    onChange={(e) => setMotivationForm((f) => ({ ...f, title: e.target.value }))}
                    maxLength={100}
                    className="w-full px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500"
                  />
                  <textarea
                    placeholder="Body (e.g., Champions are made when no one is watching...)"
                    value={motivationForm.body}
                    onChange={(e) => setMotivationForm((f) => ({ ...f, body: e.target.value }))}
                    maxLength={500}
                    rows={3}
                    className="w-full px-4 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-amber-500 resize-none"
                  />
                  <div className="flex gap-2">
                    <button
                      onClick={handleSaveMotivation}
                      disabled={savingMotivation}
                      className="px-4 py-2 bg-amber-500 text-white text-sm font-medium rounded-lg hover:bg-amber-600 transition-colors disabled:opacity-50"
                    >
                      {savingMotivation ? 'Saving...' : editingMotivationId ? 'Update' : 'Create'}
                    </button>
                    <button
                      onClick={() => {
                        setShowMotivationForm(false);
                        setEditingMotivationId(null);
                        setMotivationForm({ title: '', body: '' });
                      }}
                      className="px-4 py-2 bg-gray-200 text-gray-700 text-sm font-medium rounded-lg hover:bg-gray-300 transition-colors"
                    >
                      Cancel
                    </button>
                  </div>
                </div>
              </div>
            )}

            <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 sm:gap-6">
              {/* ─── Inactivity Messages ─── */}
              <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6">
                <div className="flex items-center justify-between mb-2 gap-2">
                  <div className="flex items-center gap-2 sm:gap-3 min-w-0">
                    <h3 className="text-sm sm:text-lg font-semibold text-blue-700 truncate">Inactivity Messages</h3>
                    {motivationStats && (
                      <span className="text-xs bg-blue-50 text-blue-600 px-2 py-0.5 rounded-full font-medium">
                        {motivationStats.inactivityContent} active
                      </span>
                    )}
                  </div>
                  <button
                    onClick={() => {
                      setMotivationForm({ title: '', body: '' });
                      setEditingMotivationId(null);
                      setMotivationFormRuleType('inactivity');
                      setShowMotivationForm(true);
                    }}
                    className="px-3 py-1.5 bg-blue-500 text-white text-xs font-medium rounded-lg hover:bg-blue-600 transition-colors"
                  >
                    Add Message
                  </button>
                </div>

                {/* Inactivity Rule Settings */}
                <div className="bg-blue-50 rounded-lg p-3 mb-4">
                  <div className="flex items-center justify-between mb-2">
                    <p className="text-xs text-blue-700 font-medium">Send when user hasn't opened app</p>
                    <button
                      onClick={() => updateSetting('motivation_inactivity_enabled', getSetting('motivation_inactivity_enabled') === 'true' ? 'false' : 'true')}
                      className={`relative inline-flex h-5 w-9 items-center rounded-full transition-colors ${
                        getSetting('motivation_inactivity_enabled') === 'true' ? 'bg-blue-500' : 'bg-gray-300'
                      }`}
                    >
                      <span className={`inline-block h-3 w-3 transform rounded-full bg-white transition-transform ${
                        getSetting('motivation_inactivity_enabled') === 'true' ? 'translate-x-5' : 'translate-x-1'
                      }`} />
                    </button>
                  </div>
                  <div className="flex items-center gap-2">
                    <label className="text-xs text-blue-600">Inactive for</label>
                    <input
                      type="number"
                      min="1"
                      max="30"
                      value={getSetting('motivation_inactivity_days') || '2'}
                      onChange={(e) => updateSetting('motivation_inactivity_days', e.target.value)}
                      className="w-14 px-2 py-0.5 border border-blue-200 rounded text-xs text-center focus:outline-none focus:ring-2 focus:ring-blue-400"
                    />
                    <label className="text-xs text-blue-600">days</label>
                  </div>
                </div>

                {/* Inactivity Content Table */}
                {loadingMotivation ? (
                  <div className="flex justify-center py-8">
                    <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-blue-500" />
                  </div>
                ) : inactivityContent.length === 0 ? (
                  <div className="text-center py-8">
                    <p className="text-gray-400 text-sm">No inactivity messages yet</p>
                  </div>
                ) : (
                  <div className="space-y-2">
                    {inactivityContent.map((item) => (
                      <div key={item.uuid} className="border border-gray-100 rounded-lg p-3 hover:bg-gray-50">
                        <div className="flex items-start justify-between gap-2">
                          <div className="flex-1 min-w-0">
                            <p className="text-sm font-medium text-gray-900">{item.title}</p>
                            <p className="text-xs text-gray-500 mt-1 line-clamp-2">{item.body}</p>
                          </div>
                          <div className="flex items-center gap-2 shrink-0">
                            <button
                              onClick={() => handleToggleMotivationActive(item)}
                              className={`relative inline-flex h-4 w-8 items-center rounded-full transition-colors ${
                                item.isActive ? 'bg-green-500' : 'bg-gray-300'
                              }`}
                            >
                              <span className={`inline-block h-2.5 w-2.5 transform rounded-full bg-white transition-transform ${
                                item.isActive ? 'translate-x-4' : 'translate-x-1'
                              }`} />
                            </button>
                            <button
                              onClick={() => {
                                setMotivationForm({ title: item.title, body: item.body });
                                setEditingMotivationId(item.uuid);
                                setMotivationFormRuleType('inactivity');
                                setShowMotivationForm(true);
                              }}
                              className="text-xs text-amber-600 hover:text-amber-700 font-medium"
                            >
                              Edit
                            </button>
                            <button
                              onClick={() => handleDeleteMotivation(item.uuid)}
                              disabled={deletingMotivation === item.uuid}
                              className="text-xs text-red-500 hover:text-red-600 font-medium disabled:opacity-50"
                            >
                              {deletingMotivation === item.uuid ? '...' : 'Delete'}
                            </button>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}

                {inactivityTotalPages > 1 && (
                  <div className="flex items-center justify-center gap-2 mt-3 pt-3 border-t border-gray-100">
                    <button
                      onClick={() => setInactivityPage((p) => Math.max(1, p - 1))}
                      disabled={inactivityPage === 1}
                      className="px-2 py-0.5 text-xs border border-gray-200 rounded hover:bg-gray-50 disabled:opacity-50"
                    >
                      Prev
                    </button>
                    <span className="text-xs text-gray-500">{inactivityPage}/{inactivityTotalPages}</span>
                    <button
                      onClick={() => setInactivityPage((p) => Math.min(inactivityTotalPages, p + 1))}
                      disabled={inactivityPage === inactivityTotalPages}
                      className="px-2 py-0.5 text-xs border border-gray-200 rounded hover:bg-gray-50 disabled:opacity-50"
                    >
                      Next
                    </button>
                  </div>
                )}
              </div>

              {/* ─── Periodic Messages ─── */}
              <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6">
                <div className="flex items-center justify-between mb-2 gap-2">
                  <div className="flex items-center gap-2 sm:gap-3 min-w-0">
                    <h3 className="text-sm sm:text-lg font-semibold text-purple-700 truncate">Periodic Messages</h3>
                    {motivationStats && (
                      <span className="text-xs bg-purple-50 text-purple-600 px-2 py-0.5 rounded-full font-medium">
                        {motivationStats.periodicContent} active
                      </span>
                    )}
                  </div>
                  <button
                    onClick={() => {
                      setMotivationForm({ title: '', body: '' });
                      setEditingMotivationId(null);
                      setMotivationFormRuleType('periodic');
                      setShowMotivationForm(true);
                    }}
                    className="px-3 py-1.5 bg-purple-500 text-white text-xs font-medium rounded-lg hover:bg-purple-600 transition-colors"
                  >
                    Add Message
                  </button>
                </div>

                {/* Periodic Rule Settings */}
                <div className="bg-purple-50 rounded-lg p-3 mb-4">
                  <div className="flex items-center justify-between mb-2">
                    <p className="text-xs text-purple-700 font-medium">Send to all users on a schedule</p>
                    <button
                      onClick={() => updateSetting('motivation_periodic_enabled', getSetting('motivation_periodic_enabled') === 'true' ? 'false' : 'true')}
                      className={`relative inline-flex h-5 w-9 items-center rounded-full transition-colors ${
                        getSetting('motivation_periodic_enabled') === 'true' ? 'bg-purple-500' : 'bg-gray-300'
                      }`}
                    >
                      <span className={`inline-block h-3 w-3 transform rounded-full bg-white transition-transform ${
                        getSetting('motivation_periodic_enabled') === 'true' ? 'translate-x-5' : 'translate-x-1'
                      }`} />
                    </button>
                  </div>
                  <div className="flex items-center gap-2">
                    <label className="text-xs text-purple-600">Every</label>
                    <input
                      type="number"
                      min="1"
                      max="30"
                      value={getSetting('motivation_periodic_days') || '3'}
                      onChange={(e) => updateSetting('motivation_periodic_days', e.target.value)}
                      className="w-14 px-2 py-0.5 border border-purple-200 rounded text-xs text-center focus:outline-none focus:ring-2 focus:ring-purple-400"
                    />
                    <label className="text-xs text-purple-600">days</label>
                  </div>
                </div>

                {/* Periodic Content Table */}
                {loadingMotivation ? (
                  <div className="flex justify-center py-8">
                    <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-purple-500" />
                  </div>
                ) : periodicContent.length === 0 ? (
                  <div className="text-center py-8">
                    <p className="text-gray-400 text-sm">No periodic messages yet</p>
                  </div>
                ) : (
                  <div className="space-y-2">
                    {periodicContent.map((item) => (
                      <div key={item.uuid} className="border border-gray-100 rounded-lg p-3 hover:bg-gray-50">
                        <div className="flex items-start justify-between gap-2">
                          <div className="flex-1 min-w-0">
                            <p className="text-sm font-medium text-gray-900">{item.title}</p>
                            <p className="text-xs text-gray-500 mt-1 line-clamp-2">{item.body}</p>
                          </div>
                          <div className="flex items-center gap-2 shrink-0">
                            <button
                              onClick={() => handleToggleMotivationActive(item)}
                              className={`relative inline-flex h-4 w-8 items-center rounded-full transition-colors ${
                                item.isActive ? 'bg-green-500' : 'bg-gray-300'
                              }`}
                            >
                              <span className={`inline-block h-2.5 w-2.5 transform rounded-full bg-white transition-transform ${
                                item.isActive ? 'translate-x-4' : 'translate-x-1'
                              }`} />
                            </button>
                            <button
                              onClick={() => {
                                setMotivationForm({ title: item.title, body: item.body });
                                setEditingMotivationId(item.uuid);
                                setMotivationFormRuleType('periodic');
                                setShowMotivationForm(true);
                              }}
                              className="text-xs text-amber-600 hover:text-amber-700 font-medium"
                            >
                              Edit
                            </button>
                            <button
                              onClick={() => handleDeleteMotivation(item.uuid)}
                              disabled={deletingMotivation === item.uuid}
                              className="text-xs text-red-500 hover:text-red-600 font-medium disabled:opacity-50"
                            >
                              {deletingMotivation === item.uuid ? '...' : 'Delete'}
                            </button>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}

                {periodicTotalPages > 1 && (
                  <div className="flex items-center justify-center gap-2 mt-3 pt-3 border-t border-gray-100">
                    <button
                      onClick={() => setPeriodicPage((p) => Math.max(1, p - 1))}
                      disabled={periodicPage === 1}
                      className="px-2 py-0.5 text-xs border border-gray-200 rounded hover:bg-gray-50 disabled:opacity-50"
                    >
                      Prev
                    </button>
                    <span className="text-xs text-gray-500">{periodicPage}/{periodicTotalPages}</span>
                    <button
                      onClick={() => setPeriodicPage((p) => Math.min(periodicTotalPages, p + 1))}
                      disabled={periodicPage === periodicTotalPages}
                      className="px-2 py-0.5 text-xs border border-gray-200 rounded hover:bg-gray-50 disabled:opacity-50"
                    >
                      Next
                    </button>
                  </div>
                )}
              </div>
            </div>

            {/* ─── Sent History ─── */}
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 p-4 sm:p-6 mt-4 sm:mt-6">
              <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 mb-4">
                <div>
                  <h3 className="text-sm sm:text-lg font-semibold text-gray-900">Sent History</h3>
                  <p className="text-xs text-gray-500 mt-0.5">{logsTotal} total notifications sent</p>
                </div>
                <div className="flex items-center gap-2">
                  {(['all', 'inactivity', 'periodic'] as const).map((f) => (
                    <button
                      key={f}
                      onClick={() => { setLogsRuleFilter(f); setLogsPage(1); }}
                      className={`px-3 py-1 text-xs font-medium rounded-full transition-colors ${
                        logsRuleFilter === f
                          ? f === 'inactivity' ? 'bg-blue-500 text-white' : f === 'periodic' ? 'bg-purple-500 text-white' : 'bg-gray-800 text-white'
                          : 'bg-gray-100 text-gray-600 hover:bg-gray-200'
                      }`}
                    >
                      {f === 'all' ? 'All' : f === 'inactivity' ? 'Inactivity' : 'Periodic'}
                    </button>
                  ))}
                </div>
              </div>

              {loadingLogs ? (
                <div className="flex justify-center py-8">
                  <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-amber-500" />
                </div>
              ) : motivationLogs.length === 0 ? (
                <div className="text-center py-8">
                  <p className="text-gray-400 text-sm">No notifications sent yet</p>
                </div>
              ) : (
                <>
                  {/* Desktop table */}
                  <div className="hidden sm:block overflow-x-auto">
                    <table className="w-full text-sm">
                      <thead>
                        <tr className="border-b border-gray-100">
                          <th className="text-left py-2 px-3 text-xs font-medium text-gray-500">User</th>
                          <th className="text-left py-2 px-3 text-xs font-medium text-gray-500">Message</th>
                          <th className="text-left py-2 px-3 text-xs font-medium text-gray-500">Rule</th>
                          <th className="text-left py-2 px-3 text-xs font-medium text-gray-500">Status</th>
                          <th className="text-left py-2 px-3 text-xs font-medium text-gray-500">Date</th>
                        </tr>
                      </thead>
                      <tbody>
                        {motivationLogs.map((log) => (
                          <tr key={log.uuid} className="border-b border-gray-50 hover:bg-gray-50">
                            <td className="py-2.5 px-3">
                              <p className="text-sm font-medium text-gray-900 truncate max-w-[160px]">{log.userFullName || 'Unknown'}</p>
                              <p className="text-xs text-gray-400 truncate max-w-[160px]">{log.userEmail || log.userId}</p>
                            </td>
                            <td className="py-2.5 px-3">
                              <p className="text-sm font-medium text-gray-700 truncate max-w-[200px]">{log.contentTitle || 'Deleted'}</p>
                              <p className="text-xs text-gray-400 truncate max-w-[200px]">{log.contentBody || ''}</p>
                            </td>
                            <td className="py-2.5 px-3">
                              <span className={`inline-block px-2 py-0.5 text-xs font-medium rounded-full ${
                                log.ruleType === 'inactivity'
                                  ? 'bg-blue-50 text-blue-600'
                                  : 'bg-purple-50 text-purple-600'
                              }`}>
                                {log.ruleType}
                              </span>
                            </td>
                            <td className="py-2.5 px-3">
                              {log.isCancelled ? (
                                <span className="inline-block px-2 py-0.5 text-xs font-medium rounded-full bg-red-50 text-red-600">Cancelled</span>
                              ) : log.isSent ? (
                                <span className="inline-block px-2 py-0.5 text-xs font-medium rounded-full bg-green-50 text-green-600">Delivered</span>
                              ) : (
                                <span className="inline-block px-2 py-0.5 text-xs font-medium rounded-full bg-amber-50 text-amber-600">Pending</span>
                              )}
                            </td>
                            <td className="py-2.5 px-3 text-xs text-gray-500 whitespace-nowrap">
                              {new Date(log.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}
                              <br />
                              <span className="text-gray-400">{new Date(log.createdAt).toLocaleTimeString('en-US', { hour: '2-digit', minute: '2-digit' })}</span>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>

                  {/* Mobile cards */}
                  <div className="sm:hidden space-y-3">
                    {motivationLogs.map((log) => (
                      <div key={log.uuid} className="border border-gray-100 rounded-lg p-3">
                        <div className="flex items-center justify-between mb-2">
                          <span className={`inline-block px-2 py-0.5 text-xs font-medium rounded-full ${
                            log.ruleType === 'inactivity' ? 'bg-blue-50 text-blue-600' : 'bg-purple-50 text-purple-600'
                          }`}>
                            {log.ruleType}
                          </span>
                          {log.isCancelled ? (
                            <span className="text-xs font-medium text-red-600">Cancelled</span>
                          ) : log.isSent ? (
                            <span className="text-xs font-medium text-green-600">Delivered</span>
                          ) : (
                            <span className="text-xs font-medium text-amber-600">Pending</span>
                          )}
                        </div>
                        <p className="text-sm font-medium text-gray-900">{log.contentTitle || 'Deleted'}</p>
                        <p className="text-xs text-gray-500 mt-0.5 line-clamp-1">{log.contentBody || ''}</p>
                        <div className="flex items-center justify-between mt-2 pt-2 border-t border-gray-50">
                          <p className="text-xs text-gray-500">{log.userFullName || log.userEmail || log.userId}</p>
                          <p className="text-xs text-gray-400">{new Date(log.createdAt).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}</p>
                        </div>
                      </div>
                    ))}
                  </div>
                </>
              )}

              {/* Pagination */}
              {logsTotalPages > 1 && (
                <div className="flex items-center justify-between mt-4 pt-3 border-t border-gray-100">
                  <p className="text-xs text-gray-500">Page {logsPage} of {logsTotalPages}</p>
                  <div className="flex items-center gap-2">
                    <button
                      onClick={() => setLogsPage((p) => Math.max(1, p - 1))}
                      disabled={logsPage === 1}
                      className="px-3 py-1 text-xs border border-gray-200 rounded-lg hover:bg-gray-50 disabled:opacity-50"
                    >
                      Prev
                    </button>
                    <button
                      onClick={() => setLogsPage((p) => Math.min(logsTotalPages, p + 1))}
                      disabled={logsPage === logsTotalPages}
                      className="px-3 py-1 text-xs border border-gray-200 rounded-lg hover:bg-gray-50 disabled:opacity-50"
                    >
                      Next
                    </button>
                  </div>
                </div>
              )}
            </div>
          </>
        )}
      </div>

      {/* Reference Detail Modal */}
      {refModal.open && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40">
          <div className="bg-white rounded-xl shadow-xl w-full max-w-md mx-4 overflow-hidden">
            <div className="flex items-center justify-between px-5 py-4 border-b border-gray-100">
              <h3 className="text-base font-semibold text-gray-900">
                {refModal.data?.referenceType === 'training_plan_day'
                  ? 'Training Day Details'
                  : refModal.data?.referenceType === 'plan_event'
                    ? 'Event Details'
                    : 'Reference Details'}
              </h3>
              <button
                type="button"
                onClick={() => setRefModal({ open: false, loading: false, notificationId: null, data: null })}
                className="p-1 text-gray-400 hover:text-gray-600 rounded-lg hover:bg-gray-100"
                title="Close"
              >
                <svg className="w-5 h-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <div className="px-5 py-4">
              {refModal.loading ? (
                <div className="flex justify-center py-8">
                  <div className="animate-spin rounded-full h-6 w-6 border-b-2 border-amber-500" />
                </div>
              ) : !refModal.data?.data ? (
                <p className="text-sm text-gray-500 text-center py-6">
                  Reference data not found (may have been deleted)
                </p>
              ) : refModal.data.referenceType === 'training_plan_day' ? (
                <div className="space-y-4">
                  {/* Session info */}
                  <div>
                    <p className="text-xs font-medium text-gray-400 uppercase mb-1">Session</p>
                    {refModal.data.data.session ? (
                      <div className="bg-amber-50 rounded-lg px-3 py-2">
                        <p className="text-sm font-semibold text-gray-900">{refModal.data.data.session.name}</p>
                        <p className="text-xs text-gray-500">Level: {refModal.data.data.session.level}</p>
                      </div>
                    ) : (
                      <p className="text-sm text-gray-400">No session assigned</p>
                    )}
                  </div>
                  {/* Day info */}
                  <div>
                    <p className="text-xs font-medium text-gray-400 uppercase mb-1">Training Day</p>
                    <div className="grid grid-cols-2 gap-2 text-sm">
                      <div className="bg-gray-50 rounded-lg px-3 py-2">
                        <p className="text-xs text-gray-400">Date</p>
                        <p className="font-medium text-gray-900">{refModal.data.data.day.date}</p>
                      </div>
                      <div className="bg-gray-50 rounded-lg px-3 py-2">
                        <p className="text-xs text-gray-400">Day #</p>
                        <p className="font-medium text-gray-900">{refModal.data.data.day.dayOrder}</p>
                      </div>
                      <div className="bg-gray-50 rounded-lg px-3 py-2">
                        <p className="text-xs text-gray-400">Completed</p>
                        <p className="font-medium text-gray-900">{refModal.data.data.day.isCompleted ? 'Yes' : 'No'}</p>
                      </div>
                      {refModal.data.data.day.completedAt && (
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Completed At</p>
                          <p className="font-medium text-gray-900">{formatDate(refModal.data.data.day.completedAt)}</p>
                        </div>
                      )}
                    </div>
                  </div>
                  {/* Plan info */}
                  {refModal.data.data.plan && (
                    <div>
                      <p className="text-xs font-medium text-gray-400 uppercase mb-1">Plan</p>
                      <div className="grid grid-cols-2 gap-2 text-sm">
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Duration</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.durationDays} days</p>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Days/Week</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.daysPerWeek}</p>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Level</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.level}</p>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Status</p>
                          <span className={`inline-block px-2 py-0.5 text-xs font-medium rounded-full ${
                            refModal.data.data.plan.status === 'active'
                              ? 'bg-green-100 text-green-700'
                              : refModal.data.data.plan.status === 'completed'
                                ? 'bg-blue-100 text-blue-700'
                                : 'bg-gray-100 text-gray-600'
                          }`}>
                            {refModal.data.data.plan.status}
                          </span>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">Start</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.startDate}</p>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2">
                          <p className="text-xs text-gray-400">End</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.endDate}</p>
                        </div>
                        <div className="bg-gray-50 rounded-lg px-3 py-2 col-span-2">
                          <p className="text-xs text-gray-400">Preferred Days</p>
                          <p className="font-medium text-gray-900">{refModal.data.data.plan.preferredDays?.join(', ')}</p>
                        </div>
                      </div>
                    </div>
                  )}
                </div>
              ) : refModal.data.referenceType === 'plan_event' ? (
                <div className="space-y-3">
                  <div>
                    <p className="text-xs font-medium text-gray-400 uppercase mb-1">Event</p>
                    <div className="bg-blue-50 rounded-lg px-3 py-2">
                      <div className="flex items-center gap-2">
                        {refModal.data.data.event.color && (
                          <span
                            className="inline-block w-3 h-3 rounded-full flex-shrink-0"
                            style={{ backgroundColor: refModal.data.data.event.color }}
                          />
                        )}
                        <p className="text-sm font-semibold text-gray-900">{refModal.data.data.event.title}</p>
                      </div>
                    </div>
                  </div>
                  <div className="grid grid-cols-2 gap-2 text-sm">
                    <div className="bg-gray-50 rounded-lg px-3 py-2">
                      <p className="text-xs text-gray-400">Date</p>
                      <p className="font-medium text-gray-900">{refModal.data.data.event.date}</p>
                    </div>
                  </div>
                  {refModal.data.data.event.note && (
                    <div>
                      <p className="text-xs font-medium text-gray-400 uppercase mb-1">Note</p>
                      <div className="bg-gray-50 rounded-lg px-3 py-2">
                        <p className="text-sm text-gray-700">{refModal.data.data.event.note}</p>
                      </div>
                    </div>
                  )}
                </div>
              ) : (
                <p className="text-sm text-gray-500 text-center py-6">No details available</p>
              )}
            </div>
          </div>
        </div>
      )}
    </Layout>
  );
}
