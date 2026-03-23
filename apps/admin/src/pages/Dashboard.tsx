import { useEffect, useState } from 'react';
import { adminApi } from '../lib/api';
import Layout from '../components/Layout';

interface Stats {
  totalUsers: number;
  activeUsers: number;
  verifiedUsers: number;
  inactiveUsers: number;
  unverifiedUsers: number;
}

export default function Dashboard() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadStats();
  }, []);

  const loadStats = async () => {
    try {
      const response = await adminApi.getStats();
      setStats(response.data.data);
    } catch (error) {
      console.error('Failed to load stats:', error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Layout>
      <div className="p-8">
        <div className="mb-8">
          <h1 className="text-3xl font-bold text-gray-900">Dashboard</h1>
          <p className="text-gray-600 mt-1">Welcome to the BALR admin panel</p>
        </div>

          {loading ? (
            <div className="text-center py-12">
              <div className="text-gray-500">Loading statistics...</div>
            </div>
          ) : (
            <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3">
              <StatCard
                title="Total Users"
                value={stats?.totalUsers || 0}
                color="bg-blue-500"
              />
              <StatCard
                title="Active Users"
                value={stats?.activeUsers || 0}
                color="bg-green-500"
              />
              <StatCard
                title="Verified Users"
                value={stats?.verifiedUsers || 0}
                color="bg-indigo-500"
              />
              <StatCard
                title="Inactive Users"
                value={stats?.inactiveUsers || 0}
                color="bg-yellow-500"
              />
              <StatCard
                title="Unverified Users"
                value={stats?.unverifiedUsers || 0}
                color="bg-red-500"
              />
            </div>
          )}
      </div>
    </Layout>
  );
}

function StatCard({ title, value, color }: { title: string; value: number; color: string }) {
  return (
    <div className="bg-white overflow-hidden shadow-lg rounded-lg border-t-4 border-gold-middle hover:shadow-xl transition-shadow">
      <div className="p-5">
        <div className="flex items-center">
          <div className="flex-shrink-0">
            <div className={`${color} rounded-md p-3`}>
              <svg
                className="h-6 w-6 text-white"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  strokeWidth={2}
                  d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z"
                />
              </svg>
            </div>
          </div>
          <div className="ml-5 w-0 flex-1">
            <dl>
              <dt className="text-sm font-medium text-gray-500 truncate">{title}</dt>
              <dd className="text-3xl font-bold bg-gradient-to-r from-gold-start to-gold-middle bg-clip-text text-transparent">{value}</dd>
            </dl>
          </div>
        </div>
      </div>
    </div>
  );
}
