import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import Layout from '../components/Layout';
import { sessionsApi } from '../lib/api';
import type { SessionPlan } from '../lib/api';
import { toast } from 'react-toastify';

export default function Sessions() {
  const [sessions, setSessions] = useState<SessionPlan[]>([]);
  const [loading, setLoading] = useState(true);
  const [levelFilter, setLevelFilter] = useState<"Beginner" | "Advanced">(
    "Beginner"
  );
  const navigate = useNavigate();

  useEffect(() => {
    loadSessions();
  }, []);

  const loadSessions = async () => {
    try {
      const response = await sessionsApi.getSessions();
      setSessions(response.data.data);
    } catch (error) {
      console.error('Failed to load sessions:', error);
      toast.error('Failed to load sessions');
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Are you sure? This will delete the session and all associated data.')) return;

    try {
      await sessionsApi.deleteSession(id);
      toast.success('Session deleted successfully');
      loadSessions();
    } catch (error) {
      console.error('Failed to delete session:', error);
      toast.error('Failed to delete session');
    }
  };

  return (
    <Layout>
      <div className="p-8">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">Sessions</h1>
            <p className="text-gray-600 mt-1">Manage training sessions</p>
          </div>
          <button
            onClick={() => navigate(`/sessions/new?level=${levelFilter}`)}
            className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg transition-all"
          >
            + Create Session
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="text-gray-500">Loading sessions...</div>
          </div>
        ) : sessions.length === 0 ? (
          <div className="text-center py-12">
            <div className="text-gray-500 mb-4">No sessions found</div>
                <button
                  onClick={() => navigate(`/sessions/new?level=${levelFilter}`)}
                  className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg transition-all"
                >
                  Create Your First Session
                </button>
          </div>
        ) : (
          <>
            {/* Level Filter Tabs */}
            <div className="mb-6 flex space-x-2">
              <button
                onClick={() => setLevelFilter("Beginner")}
                className={`px-4 py-2 rounded-lg transition-all ${
                  levelFilter === "Beginner"
                    ? "bg-gradient-to-r from-gold-start to-gold-middle text-white"
                    : "bg-gray-200 text-gray-700 hover:bg-gray-300"
                }`}
              >
                Beginner
              </button>
              <button
                onClick={() => setLevelFilter("Advanced")}
                className={`px-4 py-2 rounded-lg transition-all ${
                  levelFilter === "Advanced"
                    ? "bg-gradient-to-r from-gold-start to-gold-middle text-white"
                    : "bg-gray-200 text-gray-700 hover:bg-gray-300"
                }`}
              >
                Advanced
              </button>
            </div>

            {sessions.filter((session) => session.level === levelFilter).length === 0 ? (
              <div className="text-center py-12">
                <div className="text-gray-500 mb-4">No {levelFilter} sessions found</div>
                <button
                  onClick={() => navigate(`/sessions/new?level=${levelFilter}`)}
                  className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg transition-all"
                >
                  Create {levelFilter} Session
                </button>
              </div>
            ) : (
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-6">
                {sessions
                  .filter((session) => session.level === levelFilter)
                  .map((session) => (
              <div
                key={session.uuid}
                className="bg-white rounded-lg shadow-lg overflow-hidden hover:shadow-xl transition-shadow"
              >
                <div onClick={() => navigate(`/sessions/${session.uuid}`)} className="cursor-pointer">
                  <div className="relative h-48">
                    <img
                      src={session.image}
                      alt={session.name}
                      className="w-full h-full object-cover"
                    />
                    <div className="absolute inset-0 bg-gradient-to-t from-black/70 to-transparent" />
                    <h3 className="absolute bottom-4 left-4 text-white text-xl font-bold">
                      {session.name}
                    </h3>
                  </div>
                </div>
                <div className="p-4 flex justify-end space-x-2">
                  <button
                    onClick={() => navigate(`/sessions/${session.uuid}`)}
                    className="px-3 py-1 text-sm bg-blue-500 text-white rounded hover:bg-blue-600"
                  >
                    Edit
                  </button>
                  <button
                    onClick={() => handleDelete(session.uuid)}
                    className="px-3 py-1 text-sm bg-red-500 text-white rounded hover:bg-red-600"
                  >
                    Delete
                  </button>
                </div>
              </div>
                  ))}
              </div>
            )}
          </>
        )}
      </div>
    </Layout>
  );
}

