import type { DragEndEvent } from "@dnd-kit/core";
import {
  closestCenter,
  DndContext,
  KeyboardSensor,
  PointerSensor,
  useSensor,
  useSensors,
} from "@dnd-kit/core";
import {
  arrayMove,
  SortableContext,
  sortableKeyboardCoordinates,
  useSortable,
  verticalListSortingStrategy,
} from "@dnd-kit/sortable";
import { CSS } from "@dnd-kit/utilities";
import { useEffect, useState } from "react";
import { useNavigate, useParams, useSearchParams } from "react-router-dom";
import { toast } from "react-toastify";
import Layout from "../components/Layout";
import type { Drill, DrillWithSessionUsage, DrillCategory } from "../lib/api";
import { sessionsApi, drillsApi } from "../lib/api";

type TabType = "select" | "order";

interface SelectedDrill {
  drill: Drill;
  order: number;
}

// Sortable Drill Item Component - for new sessions (allows reordering)
function SortableDrillItem({
  item,
  index,
  totalItems,
  onRemove,
  onMoveUp,
  onMoveDown,
  categoryTitle,
}: {
  item: SelectedDrill;
  index: number;
  totalItems: number;
  onRemove: () => void;
  onMoveUp: () => void;
  onMoveDown: () => void;
  categoryTitle?: string | null;
}) {
  const {
    attributes,
    listeners,
    setNodeRef,
    transform,
    transition,
    isDragging,
  } = useSortable({ id: item.drill.uuid });

  const style = {
    transform: CSS.Transform.toString(transform),
    transition,
    opacity: isDragging ? 0.5 : 1,
  };

  return (
    <div
      ref={setNodeRef}
      style={style}
      className="bg-white rounded-lg shadow p-4 flex items-center gap-4 border-2 border-gray-200"
    >
      <div
        {...attributes}
        {...listeners}
        className="cursor-grab active:cursor-grabbing text-gray-400 hover:text-gray-600"
      >
        <svg className="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M4 8h16M4 16h16" />
        </svg>
      </div>
      <div className="flex-shrink-0 w-12 h-12 rounded bg-gray-100 flex items-center justify-center font-bold text-lg text-gray-700">
        {index + 1}
      </div>
      <img
        src={item.drill.image}
        alt={item.drill.title}
        className="w-16 h-16 object-cover rounded"
      />
      <div className="flex-1">
        <h4 className="font-semibold text-gray-900">{item.drill.title}</h4>
        <div className="flex items-center gap-2 mt-1">
          <p className="text-sm text-gray-500">Level: {item.drill.level}</p>
          {categoryTitle && (
            <span className="px-2 py-0.5 text-xs font-medium bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-full">
              {categoryTitle}
            </span>
          )}
        </div>
      </div>
      <div className="flex gap-2">
        <button
          onClick={onMoveUp}
          disabled={index === 0}
          className="px-2 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300 disabled:opacity-50 disabled:cursor-not-allowed"
          title="Move up"
        >
          ↑
        </button>
        <button
          onClick={onMoveDown}
          disabled={index === totalItems - 1}
          className="px-2 py-1 text-sm bg-gray-200 text-gray-700 rounded hover:bg-gray-300 disabled:opacity-50 disabled:cursor-not-allowed"
          title="Move down"
        >
          ↓
        </button>
        <button
          onClick={onRemove}
          className="px-2 py-1 text-sm bg-red-500 text-white rounded hover:bg-red-600"
          title="Remove"
        >
          ×
        </button>
      </div>
    </div>
  );
}


export default function SessionDetail() {
  const { id } = useParams();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const isNew = id === "new";
  
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  
  // Form state
  const [name, setName] = useState("");
  const [imageBase64, setImageBase64] = useState("");
  // Get level from URL params for new sessions, or from session data for edits
  const [level, setLevel] = useState<"Beginner" | "Advanced">(
    () => (searchParams.get("level") as "Beginner" | "Advanced") || "Beginner"
  );
  
  // Drill selection state
  const [allDrills, setAllDrills] = useState<DrillWithSessionUsage[]>([]);
  const [categories, setCategories] = useState<DrillCategory[]>([]);
  const [searchQuery, setSearchQuery] = useState("");
  const [drillLevelFilter, setDrillLevelFilter] = useState<"Beginner" | "Advanced">("Beginner");
  const [selectedCategoryFilter, setSelectedCategoryFilter] = useState<string>("all");
  const [selectedDrills, setSelectedDrills] = useState<SelectedDrill[]>([]);
  const [activeTab, setActiveTab] = useState<TabType>("select");

  // Drag and drop sensors (only for new sessions)
  const sensors = useSensors(
    useSensor(PointerSensor),
    useSensor(KeyboardSensor, {
      coordinateGetter: sortableKeyboardCoordinates,
    })
  );

  useEffect(() => {
    loadData();
  }, [id]);

  const loadData = async () => {
    try {
      setLoading(true);
      
      // Load categories
      const categoriesResponse = await drillsApi.getCategories();
      setCategories(categoriesResponse.data.data);
      
      // Load drills with session usage
      const drillsResponse = await sessionsApi.getDrillsWithSessionUsage();
      setAllDrills(drillsResponse.data.data);
      
      if (!isNew) {
        // Load existing session
        const sessionResponse = await sessionsApi.getSession(id!);
        const sessionData = sessionResponse.data.data;
        setName(sessionData.name);
        setImageBase64(sessionData.image);
        setLevel((sessionData.level as "Beginner" | "Advanced") || "Beginner");
        
        // Load selected drills from session
        if (sessionData.drills && sessionData.drills.length > 0) {
          const selected = sessionData.drills
            .sort((a: any, b: any) => a.order - b.order)
            .map((sd: any) => ({
              drill: sd.drill,
              order: sd.order,
            }));
          setSelectedDrills(selected);
        }
      } else {
        // For new sessions, use level from URL params
        const levelFromUrl = searchParams.get("level") as "Beginner" | "Advanced" | null;
        if (levelFromUrl) {
          setLevel(levelFromUrl);
        }
        // New sessions start with no drills selected
        setSelectedDrills([]);
      }
    } catch (error) {
      console.error("Failed to load data:", error);
      toast.error("Failed to load data");
    } finally {
      setLoading(false);
    }
  };

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      const img = new Image();
      const reader = new FileReader();

      reader.onload = (event) => {
        img.src = event.target?.result as string;
      };

      img.onload = () => {
        const canvas = document.createElement("canvas");
        const ctx = canvas.getContext("2d");

        const MAX_WIDTH = 2048;
        const MAX_HEIGHT = 1536;
        let width = img.width;
        let height = img.height;

        if (width > height) {
          if (width > MAX_WIDTH) {
            height *= MAX_WIDTH / width;
            width = MAX_WIDTH;
          }
        } else {
          if (height > MAX_HEIGHT) {
            width *= MAX_HEIGHT / height;
            height = MAX_HEIGHT;
          }
        }

        canvas.width = width;
        canvas.height = height;
        ctx?.drawImage(img, 0, 0, width, height);

        const compressedBase64 = canvas.toDataURL("image/jpeg", 0.8);
        setImageBase64(compressedBase64);
      };

      reader.readAsDataURL(file);
    }
  };

  const handleAddDrill = (drill: Drill) => {
    if (selectedDrills.some((sd) => sd.drill.uuid === drill.uuid)) {
      toast.warning("Drill already selected");
      return;
    }
    
    const newOrder = selectedDrills.length + 1;
    setSelectedDrills([...selectedDrills, { drill, order: newOrder }]);
    toast.success("Drill added");
  };

  const handleRemoveDrill = (drillId: string) => {
    const updated = selectedDrills
      .filter((sd) => sd.drill.uuid !== drillId)
      .map((sd, index) => ({ ...sd, order: index + 1 }));
    setSelectedDrills(updated);
  };

  // Reordering handlers (only used for new sessions)
  const handleMoveUp = (index: number) => {
    if (index === 0) return;
    const updated = [...selectedDrills];
    [updated[index - 1], updated[index]] = [updated[index], updated[index - 1]];
    const reordered = updated.map((sd, i) => ({ ...sd, order: i + 1 }));
    setSelectedDrills(reordered);
  };

  const handleMoveDown = (index: number) => {
    if (index === selectedDrills.length - 1) return;
    const updated = [...selectedDrills];
    [updated[index], updated[index + 1]] = [updated[index + 1], updated[index]];
    const reordered = updated.map((sd, i) => ({ ...sd, order: i + 1 }));
    setSelectedDrills(reordered);
  };

  const handleDragEnd = (event: DragEndEvent) => {
    const { active, over } = event;
    if (over && active.id !== over.id) {
      const oldIndex = selectedDrills.findIndex((sd) => sd.drill.uuid === active.id);
      const newIndex = selectedDrills.findIndex((sd) => sd.drill.uuid === over.id);
      const reordered = arrayMove(selectedDrills, oldIndex, newIndex).map((sd, i) => ({
        ...sd,
        order: i + 1,
      }));
      setSelectedDrills(reordered);
    }
  };


  const handleSave = async () => {
    if (!name || !imageBase64) {
      toast.error("Please provide session name and image");
      return;
    }

    if (selectedDrills.length === 0) {
      toast.error("Please select at least one drill");
      return;
    }

    try {
      setSaving(true);
      const drillsData = selectedDrills.map((sd) => ({
        drillId: sd.drill.uuid,
        order: sd.order,
      }));

      if (isNew) {
        await sessionsApi.createSession({
          name,
          image: imageBase64,
          level,
          drills: drillsData,
        });
        toast.success("Session created successfully");
        navigate("/sessions");
      } else {
        await sessionsApi.updateSession(id!, {
          name,
          image: imageBase64,
          level,
          drills: drillsData,
        });
        toast.success("Session updated successfully");
        navigate("/sessions");
      }
    } catch (error) {
      console.error("Failed to save session:", error);
      toast.error("Failed to save session");
    } finally {
      setSaving(false);
    }
  };

  // Create category map for quick lookup
  const categoryMap = new Map<string, string>();
  categories.forEach((cat) => {
    categoryMap.set(cat.uuid, cat.title);
  });

  const filteredDrills = allDrills.filter((drill) => {
    const matchesSearch = drill.title.toLowerCase().includes(searchQuery.toLowerCase());
    const matchesLevel = drill.level === drillLevelFilter;
    const matchesCategory = selectedCategoryFilter === "all" || 
      selectedCategoryFilter === "" || 
      drill.categoryId === selectedCategoryFilter;
    return matchesSearch && matchesLevel && matchesCategory;
  });

  if (loading) {
    return (
      <Layout>
        <div className="p-8">
          <div className="text-center py-12">
            <div className="text-gray-500">Loading...</div>
          </div>
        </div>
      </Layout>
    );
  }

  return (
    <Layout>
      <div className="p-8">
        <div className="flex justify-between items-center mb-8">
          <div>
            <h1 className="text-3xl font-bold text-gray-900">
              {isNew ? "Create Session" : "Edit Session"}
            </h1>
            <p className="text-gray-600 mt-1">
              {isNew ? "Create a new training session" : "Edit session details and drills"}
            </p>
          </div>
          <button
            onClick={() => navigate("/sessions")}
            className="px-4 py-2 text-gray-700 bg-gray-200 rounded-lg hover:bg-gray-300"
          >
            ← Back
          </button>
        </div>

        <div className="flex flex-col lg:flex-row gap-4 md:gap-6 lg:gap-8 lg:h-[calc(100vh-200px)]">
          {/* Left Column - Session Info */}
          <div className="w-full lg:w-72 xl:w-96 flex-shrink-0 lg:overflow-y-auto">
            <div className="bg-white rounded-lg shadow-lg p-6 space-y-6">
              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Session Name
                </label>
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle"
                  placeholder="Enter session name"
                />
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Level
                </label>
                <div className="px-3 py-2 bg-gray-100 border border-gray-300 rounded-md text-gray-700">
                  {level}
                </div>
                {isNew && (
                  <p className="mt-1 text-xs text-gray-500">
                    Level is set from the filter on the main page
                  </p>
                )}
              </div>

              <div>
                <label className="block text-sm font-medium text-gray-700 mb-2">
                  Session Image
                </label>
                <div className="mb-2">
                  {imageBase64 ? (
                    <img
                      src={imageBase64}
                      alt="Preview"
                      className="w-full h-48 object-cover rounded"
                    />
                  ) : (
                    <div className="w-full h-48 bg-gray-100 rounded flex items-center justify-center text-gray-400">
                      No image
                    </div>
                  )}
                </div>
                <input
                  type="file"
                  accept="image/*"
                  onChange={handleImageChange}
                  className="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle"
                />
              </div>

              <button
                onClick={handleSave}
                disabled={saving || !name || !imageBase64 || selectedDrills.length === 0}
                className="w-full px-4 py-3 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg disabled:opacity-50 disabled:cursor-not-allowed transition-all flex items-center justify-center gap-2"
              >
                {saving && (
                  <svg className="animate-spin h-5 w-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                    <circle className="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="4"></circle>
                    <path className="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                  </svg>
                )}
                {saving ? "Saving..." : isNew ? "Create Session" : "Update Session"}
              </button>
            </div>
          </div>

          {/* Right Column - Drill Selection & Ordering */}
          <div className="flex-1 flex flex-col min-h-[500px]">
            <div className="bg-white rounded-lg shadow-lg flex flex-col flex-1 overflow-hidden">
              {/* Tabs - always visible, outside scrollable area */}
              <div className="flex border-b border-gray-200 px-4 md:px-6 pt-4 md:pt-6 flex-shrink-0">
                <button
                  onClick={() => setActiveTab("select")}
                  className={`px-4 py-3 font-medium text-sm transition-colors ${
                    activeTab === "select"
                      ? "text-gold-middle border-b-2 border-gold-middle"
                      : "text-gray-500 hover:text-gray-700"
                  }`}
                >
                  Select Drills ({selectedDrills.length} selected)
                </button>
                <button
                  onClick={() => setActiveTab("order")}
                  className={`px-4 py-3 font-medium text-sm transition-colors ${
                    activeTab === "order"
                      ? "text-gold-middle border-b-2 border-gold-middle"
                      : "text-gray-500 hover:text-gray-700"
                  }`}
                >
                  Order Drills
                </button>
              </div>

              {/* Tab Content - scrollable */}
              <div className="flex-1 overflow-y-auto overflow-x-hidden p-4 md:p-6" style={{
                scrollbarWidth: 'thin',
                scrollbarColor: '#cbd5e1 #f1f5f9',
                WebkitOverflowScrolling: 'touch'
              }}>
              {/* Select Drills Tab */}
              {activeTab === "select" && (
                <div>
                  {/* Level Filter */}
                  <div className="mb-4 flex flex-wrap sm:flex-nowrap gap-2">
                    <button
                      onClick={() => setDrillLevelFilter("Beginner")}
                      className={`px-4 py-2 rounded-lg transition-all ${
                        drillLevelFilter === "Beginner"
                          ? "bg-gradient-to-r from-gold-start to-gold-middle text-white"
                          : "bg-gray-200 text-gray-700 hover:bg-gray-300"
                      }`}
                    >
                      Beginner
                    </button>
                    <button
                      onClick={() => setDrillLevelFilter("Advanced")}
                      className={`px-4 py-2 rounded-lg transition-all ${
                        drillLevelFilter === "Advanced"
                          ? "bg-gradient-to-r from-gold-start to-gold-middle text-white"
                          : "bg-gray-200 text-gray-700 hover:bg-gray-300"
                      }`}
                    >
                      Advanced
                    </button>
                  </div>

                  {/* Category Filter & Search */}
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mb-4">
                    {/* Category Filter */}
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-2">
                        Category
                      </label>
                      <select
                        value={selectedCategoryFilter}
                        onChange={(e) => setSelectedCategoryFilter(e.target.value)}
                        className="w-full px-4 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle"
                      >
                        <option value="all">All Categories</option>
                        {categories.map((category) => (
                          <option key={category.uuid} value={category.uuid}>
                            {category.title}
                          </option>
                        ))}
                      </select>
                    </div>

                    {/* Search Input */}
                    <div className="flex items-end">
                      <div className="flex-1">
                        <label className="block text-sm font-medium text-gray-700 mb-2">
                          Search
                        </label>
                        <input
                          type="text"
                          value={searchQuery}
                          onChange={(e) => setSearchQuery(e.target.value)}
                          placeholder="Search drills..."
                          className="w-full px-4 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle"
                        />
                      </div>
                    </div>
                  </div>

                  <div
                    className="space-y-3 max-h-[600px] overflow-y-auto overflow-x-hidden pr-2"
                    style={{
                      scrollbarWidth: 'thin',
                      scrollbarColor: '#cbd5e1 #f1f5f9',
                      WebkitOverflowScrolling: 'touch'
                    }}
                  >
                    {filteredDrills.map((drill) => {
                      const isSelected = selectedDrills.some(
                        (sd) => sd.drill.uuid === drill.uuid
                      );
                      const categoryTitle = categoryMap.get(drill.categoryId);

                      return (
                        <div
                          key={drill.uuid}
                          className={`rounded-lg border-2 ${
                            isSelected
                              ? "border-gold-middle bg-gold-middle/10"
                              : "border-gray-200 hover:border-gray-300"
                          } transition-all`}
                        >
                          {/* Mobile: Vertical Card */}
                          <div className="block sm:hidden">
                            <div className="relative h-32">
                              <img
                                src={drill.image}
                                alt={drill.title}
                                className="w-full h-full object-cover rounded-t-lg"
                              />
                              {drill.usedInSessions && drill.usedInSessions.length > 0 && (
                                <div className="absolute top-2 left-2 bg-yellow-500 text-white text-xs px-2 py-1 rounded">
                                  Used in {drill.usedInSessions.length} session{drill.usedInSessions.length > 1 ? "s" : ""}
                                </div>
                              )}
                            </div>
                            <div className="p-3">
                              <h4 className="font-semibold text-sm text-gray-900">
                                {drill.title}
                              </h4>
                              <p className="text-xs text-gray-500 mt-1">
                                Level: {drill.level}
                              </p>
                              {categoryTitle && (
                                <span className="inline-block mt-1 px-2 py-0.5 text-xs font-medium bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-full">
                                  {categoryTitle}
                                </span>
                              )}
                              <button
                                onClick={() => isSelected ? handleRemoveDrill(drill.uuid) : handleAddDrill(drill)}
                                className={`mt-2 w-full px-2 py-1 text-xs rounded ${
                                  isSelected
                                    ? "bg-red-500 text-white hover:bg-red-600"
                                    : "bg-gold-middle text-white hover:bg-gold-end"
                                }`}
                              >
                                {isSelected ? "Remove" : "Add"}
                              </button>
                            </div>
                          </div>

                          {/* Tablet/Desktop: Horizontal Row */}
                          <div className="hidden sm:flex items-center gap-4 p-3">
                            <div className="relative w-24 h-24 flex-shrink-0">
                              <img
                                src={drill.image}
                                alt={drill.title}
                                className="w-full h-full object-cover rounded"
                              />
                              {drill.usedInSessions && drill.usedInSessions.length > 0 && (
                                <div className="absolute -top-1 -right-1 bg-yellow-500 text-white text-xs px-2 py-0.5 rounded-full">
                                  {drill.usedInSessions.length}
                                </div>
                              )}
                            </div>

                            <div className="flex-1 min-w-0">
                              <h4 className="font-semibold text-base text-gray-900 truncate">
                                {drill.title}
                              </h4>
                              <div className="flex items-center gap-3 mt-1">
                                <p className="text-sm text-gray-600">
                                  Level: <span className="font-medium">{drill.level}</span>
                                </p>
                                {categoryTitle && (
                                  <span className="px-2 py-0.5 text-xs font-medium bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-full">
                                    {categoryTitle}
                                  </span>
                                )}
                                {drill.usedInSessions && drill.usedInSessions.length > 0 && (
                                  <span className="text-xs text-yellow-700">
                                    Used in {drill.usedInSessions.length} session{drill.usedInSessions.length > 1 ? "s" : ""}
                                  </span>
                                )}
                              </div>
                            </div>

                            <button
                              onClick={() => isSelected ? handleRemoveDrill(drill.uuid) : handleAddDrill(drill)}
                              className={`flex-shrink-0 px-6 py-2 text-sm font-medium rounded ${
                                isSelected
                                  ? "bg-red-500 text-white hover:bg-red-600"
                                  : "bg-gold-middle text-white hover:bg-gold-end"
                              }`}
                            >
                              {isSelected ? "Remove" : "Add Drill"}
                            </button>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </div>
              )}

              {/* Review Drills Tab */}
              {activeTab === "order" && (
                <div>
                  {selectedDrills.length > 0 && (
                    <div className="mb-4 p-3 rounded-lg bg-blue-50 border border-blue-200">
                      <p className="text-sm text-blue-800">
                        <strong>Note:</strong> You can reorder drills by dragging them or using the up/down buttons. Each drill unlocks after the previous one is completed.
                      </p>
                    </div>
                  )}
                  {selectedDrills.length === 0 ? (
                    <div className="text-center py-12 text-gray-500">
                      <p>No drills selected.</p>
                      <p className="mt-2">Go to "Select Drills" tab to add drills.</p>
                      <p className="mt-4 text-sm text-gray-400">
                        You can reorder drills after adding them.
                      </p>
                    </div>
                  ) : (
                    <DndContext sensors={sensors} collisionDetection={closestCenter} onDragEnd={handleDragEnd}>
                      <SortableContext items={selectedDrills.map((sd) => sd.drill.uuid)} strategy={verticalListSortingStrategy}>
                        <div className="space-y-3">
                          {selectedDrills.map((item, index) => {
                            const categoryTitle = categoryMap.get(item.drill.categoryId) || null;
                            return (
                              <SortableDrillItem
                                key={item.drill.uuid}
                                item={item}
                                index={index}
                                totalItems={selectedDrills.length}
                                onRemove={() => handleRemoveDrill(item.drill.uuid)}
                                onMoveUp={() => handleMoveUp(index)}
                                onMoveDown={() => handleMoveDown(index)}
                                categoryTitle={categoryTitle}
                              />
                            );
                          })}
                        </div>
                      </SortableContext>
                    </DndContext>
                  )}
                </div>
              )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layout>
  );
}

