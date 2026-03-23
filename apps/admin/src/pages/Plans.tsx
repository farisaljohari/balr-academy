import { useEffect, useState } from 'react';
import Layout from '../components/Layout';
import { trainingPlansApi } from '../lib/api';
import type { TrainingPlan } from '../lib/api';
import { toast } from 'react-toastify';

export default function Plans() {
  const [plans, setPlans] = useState<TrainingPlan[]>([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState<string>('all');
  const [levelFilter, setLevelFilter] = useState<string>('all');
  const [selectedPlan, setSelectedPlan] = useState<TrainingPlan | null>(null);
  const [detailLoading, setDetailLoading] = useState(false);

  useEffect(() => {
    loadPlans();
  }, []);

  const loadPlans = async () => {
    try {
      const response = await trainingPlansApi.getAll();
      setPlans(response.data.data);
    } catch (error) {
      console.error('Failed to load plans:', error);
      toast.error('Failed to load training plans');
    } finally {
      setLoading(false);
    }
  };

  const openDetail = async (plan: TrainingPlan) => {
    setDetailLoading(true);
    setSelectedPlan(plan);
    try {
      const response = await trainingPlansApi.getDetail(plan.uuid);
      setSelectedPlan(response.data.data);
    } catch (error) {
      console.error('Failed to load plan detail:', error);
      toast.error('Failed to load plan detail');
    } finally {
      setDetailLoading(false);
    }
  };

  const filteredPlans = plans.filter((plan) => {
    if (statusFilter !== 'all' && plan.status !== statusFilter) return false;
    if (levelFilter !== 'all' && plan.level !== levelFilter) return false;
    return true;
  });

  const stats = {
    total: plans.length,
    active: plans.filter((p) => p.status === 'active').length,
    completed: plans.filter((p) => p.status === 'completed').length,
  };

  return (
    <Layout>
      <div className="p-8">
        {/* Header */}
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-900">Training Plans</h1>
          <p className="text-gray-600 mt-1">View all user-generated training plans</p>
        </div>

        {/* Stats */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-8">
          <div className="bg-white rounded-xl p-5 shadow-sm border border-gray-100">
            <p className="text-sm text-gray-500">Total Plans</p>
            <p className="text-2xl font-bold text-gray-900 mt-1">{stats.total}</p>
          </div>
          <div className="bg-white rounded-xl p-5 shadow-sm border border-gray-100">
            <p className="text-sm text-gray-500">Active</p>
            <p className="text-2xl font-bold text-green-600 mt-1">{stats.active}</p>
          </div>
          <div className="bg-white rounded-xl p-5 shadow-sm border border-gray-100">
            <p className="text-sm text-gray-500">Completed</p>
            <p className="text-2xl font-bold text-blue-600 mt-1">{stats.completed}</p>
          </div>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="text-gray-500">Loading training plans...</div>
          </div>
        ) : plans.length === 0 ? (
          <div className="text-center py-12">
            <div className="text-gray-500">No training plans yet</div>
            <p className="text-gray-400 mt-2 text-sm">
              Plans will appear here once users create them in the app.
            </p>
          </div>
        ) : (
          <>
            {/* Filters */}
            <div className="mb-6 flex flex-wrap gap-2">
              {['all', 'active', 'completed'].map((status) => (
                <button
                  key={status}
                  onClick={() => setStatusFilter(status)}
                  className={`px-4 py-2 rounded-lg text-sm font-medium transition-all capitalize ${
                    statusFilter === status
                      ? 'bg-gradient-to-r from-gold-start to-gold-middle text-white'
                      : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                  }`}
                >
                  {status}
                </button>
              ))}
              <div className="w-px bg-gray-300 mx-2" />
              {['all', 'Beginner', 'Advanced'].map((level) => (
                <button
                  key={level}
                  onClick={() => setLevelFilter(level)}
                  className={`px-4 py-2 rounded-lg text-sm font-medium transition-all ${
                    levelFilter === level
                      ? 'bg-gradient-to-r from-gold-start to-gold-middle text-white'
                      : 'bg-gray-200 text-gray-700 hover:bg-gray-300'
                  }`}
                >
                  {level === 'all' ? 'All Levels' : level}
                </button>
              ))}
            </div>

            {/* Table */}
            <div className="bg-white rounded-xl shadow-sm border border-gray-100 overflow-hidden">
              <div className="overflow-x-auto">
                <table className="w-full">
                  <thead className="bg-gray-50 border-b border-gray-100">
                    <tr>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        User
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Level
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Duration
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Days/Week
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Preferred Days
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Progress
                      </th>
                      <th className="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Status
                      </th>
                      <th className="text-right px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">
                        Actions
                      </th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-gray-50">
                    {filteredPlans.map((plan) => (
                      <tr
                        key={plan.uuid}
                        className="hover:bg-gray-50 transition-colors"
                      >
                        <td className="px-6 py-4">
                          {plan.user ? (
                            <div>
                              <p className="text-sm font-medium text-gray-900">
                                {plan.user.fullName || '—'}
                              </p>
                              <p className="text-xs text-gray-500">
                                {plan.user.email}
                              </p>
                            </div>
                          ) : (
                            <span className="text-sm text-gray-400">
                              {plan.userId.substring(0, 8)}...
                            </span>
                          )}
                        </td>
                        <td className="px-6 py-4">
                          <span
                            className={`inline-block px-2.5 py-1 text-xs font-semibold rounded-full ${
                              plan.level === 'Beginner'
                                ? 'bg-blue-100 text-blue-700'
                                : 'bg-purple-100 text-purple-700'
                            }`}
                          >
                            {plan.level}
                          </span>
                        </td>
                        <td className="px-6 py-4 text-sm text-gray-600">
                          {plan.durationDays} days
                        </td>
                        <td className="px-6 py-4 text-sm text-gray-600">
                          {plan.daysPerWeek}
                        </td>
                        <td className="px-6 py-4 text-sm text-gray-600">
                          {plan.preferredDays.map((d) => d.substring(0, 3)).join(', ')}
                        </td>
                        <td className="px-6 py-4">
                          {plan.progress ? (
                            <div className="flex items-center gap-2">
                              <div className="flex-1 h-2 bg-gray-200 rounded-full overflow-hidden max-w-[100px]">
                                <div
                                  className="h-full bg-gradient-to-r from-gold-start to-gold-middle rounded-full transition-all"
                                  style={{
                                    width: `${plan.progress.percentage}%`,
                                  }}
                                />
                              </div>
                              <span className="text-xs text-gray-500 whitespace-nowrap">
                                {plan.progress.completedDays}/{plan.progress.totalDays}
                              </span>
                            </div>
                          ) : (
                            <span className="text-xs text-gray-400">—</span>
                          )}
                        </td>
                        <td className="px-6 py-4">
                          <span
                            className={`inline-block px-2.5 py-1 text-xs font-semibold rounded-full ${
                              plan.status === 'active'
                                ? 'bg-green-100 text-green-700'
                                : plan.status === 'completed'
                                ? 'bg-blue-100 text-blue-700'
                                : 'bg-gray-100 text-gray-600'
                            }`}
                          >
                            {plan.status}
                          </span>
                        </td>
                        <td className="px-6 py-4 text-right">
                          <button
                            onClick={() => openDetail(plan)}
                            className="px-3 py-1 text-sm bg-gray-100 text-gray-700 rounded-lg hover:bg-gray-200 transition-colors"
                          >
                            View
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          </>
        )}

        {/* Detail Modal */}
        {selectedPlan && (
          <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm">
            <div className="bg-white rounded-2xl shadow-2xl max-w-2xl w-full mx-4 max-h-[80vh] overflow-y-auto">
              <div className="p-6 border-b border-gray-100 flex justify-between items-start">
                <div>
                  <h2 className="text-xl font-bold text-gray-900">
                    Plan Detail
                  </h2>
                  {selectedPlan.user && (
                    <p className="text-sm text-gray-700 mt-1">
                      {selectedPlan.user.fullName || 'Unknown'} &middot;{' '}
                      <span className="text-gray-500">{selectedPlan.user.email}</span>
                    </p>
                  )}
                  <p className="text-sm text-gray-500 mt-1">
                    {selectedPlan.durationDays} days &middot; {selectedPlan.level} &middot;{' '}
                    {selectedPlan.daysPerWeek}x/week
                  </p>
                </div>
                <button
                  onClick={() => setSelectedPlan(null)}
                  className="p-1 hover:bg-gray-100 rounded-lg"
                >
                  <svg className="w-5 h-5 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M6 18L18 6M6 6l12 12" />
                  </svg>
                </button>
              </div>

              <div className="p-6">
                {detailLoading ? (
                  <div className="text-center py-8 text-gray-500">
                    Loading detail...
                  </div>
                ) : (
                  <>
                    {/* Progress */}
                    {selectedPlan.progress && (
                      <div className="mb-6">
                        <div className="flex justify-between text-sm mb-2">
                          <span className="text-gray-600">Progress</span>
                          <span className="font-semibold text-gray-900">
                            {selectedPlan.progress.completedDays} / {selectedPlan.progress.totalDays} days ({selectedPlan.progress.percentage}%)
                          </span>
                        </div>
                        <div className="h-3 bg-gray-200 rounded-full overflow-hidden">
                          <div
                            className="h-full bg-gradient-to-r from-gold-start to-gold-middle rounded-full transition-all"
                            style={{ width: `${selectedPlan.progress.percentage}%` }}
                          />
                        </div>
                      </div>
                    )}

                    {/* Info grid */}
                    <div className="grid grid-cols-2 gap-4 mb-6">
                      <div className="bg-gray-50 rounded-lg p-3">
                        <p className="text-xs text-gray-500">Start Date</p>
                        <p className="text-sm font-medium text-gray-900">
                          {new Date(selectedPlan.startDate).toLocaleDateString()}
                        </p>
                      </div>
                      <div className="bg-gray-50 rounded-lg p-3">
                        <p className="text-xs text-gray-500">End Date</p>
                        <p className="text-sm font-medium text-gray-900">
                          {new Date(selectedPlan.endDate).toLocaleDateString()}
                        </p>
                      </div>
                      <div className="bg-gray-50 rounded-lg p-3">
                        <p className="text-xs text-gray-500">Preferred Days</p>
                        <p className="text-sm font-medium text-gray-900">
                          {selectedPlan.preferredDays.join(', ')}
                        </p>
                      </div>
                      <div className="bg-gray-50 rounded-lg p-3">
                        <p className="text-xs text-gray-500">Status</p>
                        <p className="text-sm font-medium text-gray-900 capitalize">
                          {selectedPlan.status}
                        </p>
                      </div>
                    </div>

                    {/* Training Days */}
                    {selectedPlan.days && selectedPlan.days.length > 0 && (
                      <div>
                        <h3 className="text-sm font-semibold text-gray-700 mb-3">
                          Training Days ({selectedPlan.days.length})
                        </h3>
                        <div className="space-y-2 max-h-60 overflow-y-auto">
                          {selectedPlan.days.map((day) => (
                            <div
                              key={day.uuid}
                              className={`flex items-center gap-3 p-3 rounded-lg border ${
                                day.isCompleted
                                  ? 'bg-green-50 border-green-200'
                                  : 'bg-gray-50 border-gray-100'
                              }`}
                            >
                              <div
                                className={`w-8 h-8 rounded-full flex items-center justify-center text-xs font-bold ${
                                  day.isCompleted
                                    ? 'bg-green-500 text-white'
                                    : 'bg-gray-200 text-gray-600'
                                }`}
                              >
                                {day.isCompleted ? '✓' : day.dayOrder}
                              </div>
                              <div className="flex-1 min-w-0">
                                <p className="text-sm font-medium text-gray-900 truncate">
                                  {day.session?.name ?? 'Session'}
                                </p>
                                <p className="text-xs text-gray-500">
                                  {new Date(day.date).toLocaleDateString()}
                                </p>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )}
                  </>
                )}
              </div>
            </div>
          </div>
        )}
      </div>
    </Layout>
  );
}
