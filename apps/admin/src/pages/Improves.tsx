import { useEffect, useState } from 'react';
import Layout from '../components/Layout';
import { improvesApi } from '../lib/api';
import type { Improve } from '../lib/api';

export default function Improves() {
  const [improves, setImproves] = useState<Improve[]>([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [editingImprove, setEditingImprove] = useState<Improve | null>(null);
  const [name, setName] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    loadImproves();
  }, []);

  const loadImproves = async () => {
    try {
      const response = await improvesApi.getAll();
      setImproves(response.data.data);
    } catch (error) {
      console.error('Failed to load improves:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async () => {
    if (!name.trim()) {
      setError('Please provide a name');
      return;
    }

    try {
      setError('');
      if (editingImprove) {
        await improvesApi.update(editingImprove.uuid, { name });
      } else {
        await improvesApi.create({ name });
      }
      setShowModal(false);
      setName('');
      setEditingImprove(null);
      loadImproves();
    } catch (error: any) {
      console.error('Failed to save improve:', error);
      const errorMessage = error.response?.data?.message || 'Failed to save improve';
      setError(errorMessage);
    }
  };

  const handleEdit = (improve: Improve) => {
    setEditingImprove(improve);
    setName(improve.name);
    setError('');
    setShowModal(true);
  };

  const handleDelete = async (id: string) => {
    if (!confirm('Are you sure you want to delete this improve?')) return;

    try {
      await improvesApi.delete(id);
      loadImproves();
    } catch (error) {
      console.error('Failed to delete improve:', error);
      alert('Failed to delete improve');
    }
  };

  const openAddModal = () => {
    setEditingImprove(null);
    setName('');
    setError('');
    setShowModal(true);
  };

  return (
    <Layout>
      <div className="p-8">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">Improves Management</h1>
            <p className="text-gray-600 mt-1">Manage drill improvement categories</p>
          </div>
          <button
            onClick={openAddModal}
            className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg transition-all"
          >
            + Add Improve
          </button>
        </div>

        {loading ? (
          <div className="text-center py-12">
            <div className="text-gray-500">Loading improves...</div>
          </div>
        ) : improves.length === 0 ? (
          <div className="text-center py-12">
            <div className="text-gray-500">No improves found. Add your first improve!</div>
          </div>
        ) : (
          <div className="bg-white rounded-lg shadow overflow-hidden">
            <table className="min-w-full divide-y divide-gray-200">
              <thead className="bg-gray-50">
                <tr>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Name
                  </th>
                  <th className="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Created At
                  </th>
                  <th className="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
                    Actions
                  </th>
                </tr>
              </thead>
              <tbody className="bg-white divide-y divide-gray-200">
                {improves.map((improve) => (
                  <tr key={improve.uuid} className="hover:bg-gray-50">
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="text-sm font-medium text-gray-900">{improve.name}</div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap">
                      <div className="text-sm text-gray-500">
                        {new Date(improve.createdAt).toLocaleDateString()}
                      </div>
                    </td>
                    <td className="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                      <button
                        onClick={() => handleEdit(improve)}
                        className="text-blue-600 hover:text-blue-900 mr-4"
                      >
                        Edit
                      </button>
                      <button
                        onClick={() => handleDelete(improve.uuid)}
                        className="text-red-600 hover:text-red-900"
                      >
                        Delete
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {/* Modal */}
        {showModal && (
          <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
            <div className="bg-white rounded-lg p-6 max-w-md w-full">
              <h2 className="text-2xl font-bold mb-4">
                {editingImprove ? 'Edit Improve' : 'Add Improve'}
              </h2>

              {error && (
                <div className="mb-4 p-3 bg-red-100 border border-red-400 text-red-700 rounded">
                  {error}
                </div>
              )}

              <div className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Name <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="e.g., Touch, Speed, Passing"
                    className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle"
                  />
                </div>
              </div>
              <div className="flex justify-end space-x-2 mt-6">
                <button
                  onClick={() => {
                    setShowModal(false);
                    setEditingImprove(null);
                    setName('');
                    setError('');
                  }}
                  className="px-4 py-2 text-gray-700 bg-gray-200 rounded hover:bg-gray-300"
                >
                  Cancel
                </button>
                <button
                  onClick={handleSubmit}
                  className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded hover:shadow-lg"
                >
                  {editingImprove ? 'Update' : 'Create'}
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </Layout>
  );
}
