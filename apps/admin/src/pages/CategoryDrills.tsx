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
import { useNavigate, useParams } from "react-router-dom";
import { toast } from "react-toastify";
import Layout from "../components/Layout";
import type { Drill, Improve } from "../lib/api";
import { drillsApi, improvesApi } from "../lib/api";
import { getVideoUrl } from "../lib/cdn";

// Sortable Drill Card Component
function SortableDrillCard({
  drill,
  onEdit,
  onDelete,
}: {
  drill: Drill;
  onEdit: (drill: Drill) => void;
  onDelete: (id: string) => void;
}) {
  const {
    attributes,
    listeners,
    setNodeRef,
    transform,
    transition,
    isDragging,
  } = useSortable({ id: drill.uuid });

  const style = {
    transform: CSS.Transform.toString(transform),
    transition,
    opacity: isDragging ? 0.5 : 1,
  };

  return (
    <div
      ref={setNodeRef}
      style={style}
      className="bg-white rounded-lg shadow-lg overflow-hidden"
    >
      <div className="relative h-48">
        <img
          src={drill.image}
          alt={drill.title}
          className="w-full h-full object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-black/70 to-transparent" />
        <div
          {...attributes}
          {...listeners}
          className="absolute top-2 right-2 cursor-grab active:cursor-grabbing bg-white/90 rounded-full p-2 hover:bg-white"
        >
          <svg
            className="w-5 h-5 text-gray-700"
            fill="none"
            stroke="currentColor"
            viewBox="0 0 24 24"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M4 8h16M4 16h16"
            />
          </svg>
        </div>
        <h3 className="absolute bottom-4 left-4 text-white text-xl font-bold">
          {drill.title}
        </h3>
      </div>
      <div className="p-4">
        <div className="text-sm text-gray-600 space-y-1">
          {drill.touches && (
            <p>
              <strong>Touches:</strong> {drill.touches}
            </p>
          )}
          {drill.reps && (
            <p>
              <strong>Reps:</strong> {drill.reps}
            </p>
          )}
          {drill.time && (
            <p>
              <strong>Time:</strong> {drill.time} {drill.timeUnit}
            </p>
          )}
          <p>
            <strong>Level:</strong> {drill.level}
          </p>
        </div>
        <div className="flex justify-end space-x-2 mt-4">
          <button
            onClick={() => onEdit(drill)}
            className="px-3 py-1 text-sm bg-blue-500 text-white rounded hover:bg-blue-600"
          >
            Edit
          </button>
          <button
            onClick={() => onDelete(drill.uuid)}
            className="px-3 py-1 text-sm bg-red-500 text-white rounded hover:bg-red-600"
          >
            Delete
          </button>
        </div>
      </div>
    </div>
  );
}

export default function CategoryDrills() {
  const { categoryId } = useParams();
  const navigate = useNavigate();
  const [drills, setDrills] = useState<Drill[]>([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [editingDrill, setEditingDrill] = useState<Drill | null>(null);
  const [levelFilter, setLevelFilter] = useState<"Beginner" | "Advanced">(
    "Beginner"
  );
  const [availableImproves, setAvailableImproves] = useState<Improve[]>([]);
  const [formData, setFormData] = useState({
    title: "",
    image: "",
    videoUrl: "",
    touches: "",
    reps: "",
    time: "",
    timeUnit: "min",
    distanceFeet: "",
    level: "",
    improves: [] as string[],
    equipment: {
      ball: 0,
      cone: 0,
      wall: 0,
    },
    showTitle: true,
    drillType: "",
    timerPerRep: "",
    breakTimeBetweenReps: "10",
    drillSubtype: "normal",
    numberOfShoots: "",
    targetGoals: "",
  });
  const [videoFile, setVideoFile] = useState<File | null>(null);
  const [videoPreviewUrl, setVideoPreviewUrl] = useState<string | null>(null);
  const [uploadingVideo, setUploadingVideo] = useState(false);
  const [videoUploadProgress, setVideoUploadProgress] = useState(0);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [newImproveName, setNewImproveName] = useState("");
  const [isAddingImprove, setIsAddingImprove] = useState(false);
  const [uploadAbortController, setUploadAbortController] =
    useState<AbortController | null>(null);

  // Drag and drop sensors
  const sensors = useSensors(
    useSensor(PointerSensor),
    useSensor(KeyboardSensor, {
      coordinateGetter: sortableKeyboardCoordinates,
    })
  );

  const handleDragEnd = async (event: DragEndEvent) => {
    const { active, over } = event;

    if (over && active.id !== over.id) {
      const filteredDrills = drills.filter(
        (drill) => drill.level === levelFilter
      );
      const oldIndex = filteredDrills.findIndex(
        (drill) => drill.uuid === active.id
      );
      const newIndex = filteredDrills.findIndex(
        (drill) => drill.uuid === over.id
      );

      // Reorder locally first for immediate feedback
      const newFilteredDrills = arrayMove(filteredDrills, oldIndex, newIndex);

      // Update the main drills state
      const otherDrills = drills.filter((drill) => drill.level !== levelFilter);
      setDrills([...newFilteredDrills, ...otherDrills]);

      // Prepare the update payload with new sort orders (higher = top)
      const updates = newFilteredDrills.map((drill, index) => ({
        id: drill.uuid,
        sortOrder: newFilteredDrills.length - index, // Reverse order so first item has highest number
      }));

      try {
        await drillsApi.reorderDrills(updates);
        toast.success("Drill order saved successfully");
      } catch (error) {
        console.error("Failed to reorder drills:", error);
        toast.error("Failed to save drill order");
        // Reload drills to revert to server state
        loadDrills();
      }
    }
  };

  const filteredDrills = drills.filter((drill) => drill.level === levelFilter);

  useEffect(() => {
    loadImproves();
    if (categoryId) {
      loadDrills();
    }
  }, [categoryId]);

  const loadImproves = async () => {
    try {
      const response = await improvesApi.getAll();
      setAvailableImproves(response.data.data);
    } catch (error) {
      console.error("Failed to load improves:", error);
    }
  };

  const handleAddNewImprove = async () => {
    if (!newImproveName.trim()) {
      toast.warning("Please enter an improve name");
      return;
    }

    try {
      setIsAddingImprove(true);
      await improvesApi.create({ name: newImproveName.trim() });
      await loadImproves();
      setNewImproveName("");
      toast.success("Improve added successfully!");
    } catch (error) {
      console.error("Failed to add improve:", error);
      toast.error("Failed to add improve");
    } finally {
      setIsAddingImprove(false);
    }
  };

  const loadDrills = async () => {
    try {
      const response = await drillsApi.getDrillsByCategory(categoryId!);
      setDrills(response.data.data);
    } catch (error) {
      console.error("Failed to load drills:", error);
    } finally {
      setLoading(false);
    }
  };

  const handleImageChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // Compress image before converting to base64
      const img = new Image();
      const reader = new FileReader();

      reader.onload = (event) => {
        img.src = event.target?.result as string;
      };

      img.onload = () => {
        const canvas = document.createElement("canvas");
        const ctx = canvas.getContext("2d");

        // Set max dimensions (iPad full resolution)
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

        // Convert to base64 with quality compression (80% quality for better clarity on iPad)
        const compressedBase64 = canvas.toDataURL("image/jpeg", 0.8);
        setFormData({ ...formData, image: compressedBase64 });
      };

      reader.readAsDataURL(file);
    }
  };

  const handleVideoChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (file) {
      // Clean up previous preview URL
      if (videoPreviewUrl) {
        URL.revokeObjectURL(videoPreviewUrl);
      }

      // Create new preview URL
      const previewUrl = URL.createObjectURL(file);
      setVideoFile(file);
      setVideoPreviewUrl(previewUrl);
    }
  };

  const uploadVideoToS3 = async (): Promise<string | null> => {
    if (!videoFile) return null;

    // Create new abort controller for this upload
    const abortController = new AbortController();
    setUploadAbortController(abortController);

    try {
      setUploadingVideo(true);
      setVideoUploadProgress(0);

      // Configuration optimized for faster uploads
      const CHUNK_SIZE = 20 * 1024 * 1024; // 20MB chunks (fewer parts = less overhead)
      const PARALLEL_UPLOADS = 5; // Upload 5 chunks at a time for faster throughput

      // For small files (< 50MB), use the old simple upload method
      if (videoFile.size < 50 * 1024 * 1024) {
        console.log("Using simple upload for small file");
        const response = await drillsApi.uploadVideo(
          videoFile,
          (progress) => {
            setVideoUploadProgress(progress);
          },
          abortController.signal
        );
        return response.data.data.videoUrl;
      }

      console.log(`Starting multipart upload for ${videoFile.size} bytes`);

      // Step 1: Initiate multipart upload
      const fileExtension = videoFile.name.split(".").pop() || "mp4";
      const initiateResponse = await drillsApi.initiateMultipartUpload(
        fileExtension,
        videoFile.type
      );
      const { uploadId, key } = initiateResponse.data.data;

      console.log(`Upload initiated: ${uploadId}`);

      // Step 2: Split file into chunks
      const chunks: Blob[] = [];
      let offset = 0;
      while (offset < videoFile.size) {
        const chunk = videoFile.slice(offset, offset + CHUNK_SIZE);
        chunks.push(chunk);
        offset += CHUNK_SIZE;
      }

      console.log(`File split into ${chunks.length} chunks`);

      // Step 3: Upload chunks in parallel
      const uploadedParts: Array<{ PartNumber: number; ETag: string }> = [];
      let uploadedBytes = 0;

      // Upload chunks in batches
      for (let i = 0; i < chunks.length; i += PARALLEL_UPLOADS) {
        // Check if upload was cancelled
        if (abortController.signal.aborted) {
          throw new Error("Upload cancelled");
        }

        const batch = chunks.slice(i, i + PARALLEL_UPLOADS);
        const batchPromises = batch.map(async (chunk, batchIndex) => {
          const partNumber = i + batchIndex + 1;

          // Get presigned URL for this part
          const presignedResponse = await drillsApi.getPresignedPartUrl(
            key,
            uploadId,
            partNumber
          );
          const presignedUrl = presignedResponse.data.data.presignedUrl;

          // Upload the chunk directly to S3
          const etag = await drillsApi.uploadPartToS3(
            presignedUrl,
            chunk,
            abortController.signal
          );

          // Track progress
          uploadedBytes += chunk.size;
          const progress = Math.round((uploadedBytes / videoFile.size) * 100);
          setVideoUploadProgress(progress);

          return { PartNumber: partNumber, ETag: etag };
        });

        const batchResults = await Promise.all(batchPromises);
        uploadedParts.push(...batchResults);

        console.log(`Uploaded ${uploadedParts.length}/${chunks.length} parts`);
      }

      // Step 4: Complete multipart upload
      console.log("Completing multipart upload...");
      const completeResponse = await drillsApi.completeMultipartUpload(
        key,
        uploadId,
        uploadedParts
      );
      const videoUrl = completeResponse.data.data.videoUrl;

      console.log(`Upload complete: ${videoUrl}`);
      toast.success("Video uploaded successfully!");

      return videoUrl;
    } catch (error: any) {
      if (
        error.name === "CanceledError" ||
        error.code === "ERR_CANCELED" ||
        error.message === "Upload cancelled"
      ) {
        console.log("Video upload cancelled by user");
        toast.info("Video upload cancelled");
        return null;
      }
      console.error("Failed to upload video:", error);
      toast.error("Failed to upload video to S3");
      return null;
    } finally {
      setUploadingVideo(false);
      setUploadAbortController(null);
    }
  };

  const handleCancelUpload = () => {
    if (uploadAbortController) {
      uploadAbortController.abort();
      setUploadingVideo(false);
      setVideoUploadProgress(0);
      setUploadAbortController(null);
      toast.info("Upload cancelled");
    }
  };

  const handleSubmit = async () => {
    if (isSubmitting || uploadingVideo) return; // Prevent duplicate submissions

    // Validate all required fields (except equipment)
    if (!formData.title.trim()) {
      toast.warning("Title is required");
      return;
    }

    if (!formData.image) {
      toast.warning("Image is required. Please upload an image.");
      return;
    }

    if (!editingDrill && !videoFile && !formData.videoUrl) {
      toast.warning("Video is required. Please upload a video.");
      return;
    }

    // All of touches, reps, and time are required
    if (!formData.touches) {
      toast.warning("Touches is required");
      return;
    }

    if (!formData.reps) {
      toast.warning("Reps is required");
      return;
    }

    if (!formData.time) {
      toast.warning("Time is required");
      return;
    }

    if (!formData.level) {
      toast.warning("Level is required");
      return;
    }

    if (formData.improves.length === 0) {
      toast.warning("Please select at least one improvement");
      return;
    }

    if (!formData.drillType) {
      toast.warning("Drill type is required");
      return;
    }

    // Validate drill type specific fields
    if (formData.drillType === "with_timer" && !formData.timerPerRep) {
      toast.warning('Timer per rep is required for "With Timer" drill type');
      return;
    }

    if (
      (formData.drillType === "with_timer" ||
        formData.drillType === "without_timer") &&
      !formData.breakTimeBetweenReps
    ) {
      toast.warning("Break time between reps is required");
      return;
    }

    if (formData.drillType === "goal" && !formData.numberOfShoots) {
      toast.warning('Number of shoots is required for "Goal" drill type');
      return;
    }

    // Validate reps based on drill subtype
    if (formData.drillSubtype === "left_right_feet" && formData.reps) {
      const repsNum = parseInt(formData.reps);
      if (repsNum % 2 !== 0) {
        toast.warning(
          'For "Left and Right Feet" subtype, reps must be an even number (2, 4, 6, 8...)'
        );
        return;
      }
    }

    if (formData.drillSubtype === "left_right_both_feet" && formData.reps) {
      const repsNum = parseInt(formData.reps);
      if (repsNum % 3 !== 0) {
        toast.warning(
          'For "Left and Right and Both Feet" subtype, reps must be divisible by 3 (3, 6, 9, 12...)'
        );
        return;
      }
    }

    try {
      setIsSubmitting(true);

      // Upload video to S3 if a new video file was selected
      let videoUrl = formData.videoUrl;
      if (videoFile) {
        const uploadedUrl = await uploadVideoToS3();
        if (uploadedUrl) {
          videoUrl = uploadedUrl;
        } else {
          setIsSubmitting(false);
          return; // Stop if video upload failed
        }
      }

      // Ensure video URL exists
      if (!videoUrl) {
        toast.warning("Video is required. Please upload a video.");
        setIsSubmitting(false);
        return;
      }

      // Build equipment array from quantities
      const equipmentArray = [];
      if (formData.equipment.ball > 0)
        equipmentArray.push({
          icon: "sports_soccer",
          quantity: formData.equipment.ball,
        });
      if (formData.equipment.cone > 0)
        equipmentArray.push({
          icon: "traffic",
          quantity: formData.equipment.cone,
        });
      if (formData.equipment.wall > 0)
        equipmentArray.push({
          icon: "dashboard",
          quantity: formData.equipment.wall,
        });

      const data = {
        categoryId,
        title: formData.title,
        image: formData.image,
        videoUrl: videoUrl,
        touches: formData.touches || undefined,
        reps: formData.reps || undefined,
        time: formData.time || undefined,
        timeUnit: formData.time ? formData.timeUnit : undefined,
        distanceFeet: formData.distanceFeet
          ? parseFloat(formData.distanceFeet)
          : undefined,
        level: formData.level,
        improves: formData.improves,
        equipment: equipmentArray,
        showTitle: formData.showTitle,
        drillType: formData.drillType || undefined,
        timerPerRep: formData.timerPerRep
          ? parseInt(formData.timerPerRep)
          : undefined,
        breakTimeBetweenReps: formData.breakTimeBetweenReps
          ? parseInt(formData.breakTimeBetweenReps)
          : undefined,
        drillSubtype: formData.drillSubtype || undefined,
        numberOfShoots: formData.numberOfShoots
          ? parseInt(formData.numberOfShoots)
          : undefined,
        targetGoals: formData.targetGoals
          ? parseInt(formData.targetGoals)
          : undefined,
      };

      if (editingDrill) {
        await drillsApi.updateDrill(editingDrill.uuid, data);
        toast.success("Drill updated successfully!");
      } else {
        await drillsApi.createDrill(data);
        toast.success("Drill created successfully!");
      }
      setShowModal(false);
      resetForm();
      loadDrills();
    } catch (error) {
      console.error("Failed to save drill:", error);
      toast.error("Failed to save drill");
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleEdit = (drill: Drill) => {
    setEditingDrill(drill);

    // Parse equipment array to quantities
    const equipment = drill.equipment || [];
    const equipmentState = {
      ball:
        equipment.find(
          (e: any) => e.icon === "sports_soccer" || e.icon === "⚽"
        )?.quantity || 0,
      cone:
        equipment.find((e: any) => e.icon === "traffic" || e.icon === "🚧")
          ?.quantity || 0,
      wall:
        equipment.find((e: any) => e.icon === "dashboard" || e.icon === "🧱")
          ?.quantity || 0,
    };

    setFormData({
      title: drill.title,
      image: drill.image,
      videoUrl: drill.videoUrl || "",
      touches: drill.touches || "",
      reps: drill.reps || "",
      time: drill.time || "",
      timeUnit: drill.timeUnit || "min",
      distanceFeet: drill.distanceFeet?.toString() || "",
      level: drill.level || "",
      improves: drill.improves || [],
      equipment: equipmentState,
      showTitle: drill.showTitle !== undefined ? drill.showTitle : true,
      drillType: drill.drillType || "",
      timerPerRep: drill.timerPerRep?.toString() || "",
      breakTimeBetweenReps: drill.breakTimeBetweenReps?.toString() || "10",
      drillSubtype: drill.drillSubtype || "normal",
      numberOfShoots: drill.numberOfShoots?.toString() || "",
      targetGoals: drill.targetGoals?.toString() || "",
    });
    setVideoFile(null);
    setShowModal(true);
  };

  const handleDelete = async (id: string) => {
    if (!confirm("Are you sure you want to delete this drill?")) return;

    try {
      await drillsApi.deleteDrill(id);
      toast.success("Drill deleted successfully!");
      loadDrills();
    } catch (error) {
      console.error("Failed to delete drill:", error);
      toast.error("Failed to delete drill");
    }
  };

  const resetForm = () => {
    // Cancel any ongoing upload
    if (uploadAbortController) {
      uploadAbortController.abort();
      setUploadAbortController(null);
    }

    // Clean up video preview URL
    if (videoPreviewUrl) {
      URL.revokeObjectURL(videoPreviewUrl);
      setVideoPreviewUrl(null);
    }

    setFormData({
      title: "",
      image: "",
      videoUrl: "",
      touches: "",
      reps: "",
      time: "",
      timeUnit: "min",
      distanceFeet: "",
      level: levelFilter, // Auto-set level from current filter
      improves: [],
      equipment: {
        ball: 0,
        cone: 0,
        wall: 0,
      },
      showTitle: true,
      drillType: "",
      timerPerRep: "",
      breakTimeBetweenReps: "10",
      drillSubtype: "normal",
      numberOfShoots: "",
      targetGoals: "",
    });
    setVideoFile(null);
    setUploadingVideo(false);
    setVideoUploadProgress(0);
    setIsSubmitting(false);
    setEditingDrill(null);
    setNewImproveName("");
    setIsAddingImprove(false);
  };

  return (
    <Layout>
      <div className="p-8">
        <div className="flex justify-between items-center mb-8">
          <div>
            <button
              onClick={() => navigate("/drill-categories")}
              className="text-gold-start hover:text-gold-middle mb-2"
            >
              ← Back to Categories
            </button>
            <h1 className="text-3xl font-bold text-gray-900">Drills</h1>
            <p className="text-gray-600 mt-1">Manage drills in this category</p>
          </div>
          <button
            onClick={() => {
              resetForm();
              setShowModal(true);
            }}
            className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded-lg hover:shadow-lg transition-all"
          >
            + Add Drill
          </button>
        </div>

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

        {loading ? (
          <div className="text-center py-12">
            <div className="text-gray-500">Loading drills...</div>
          </div>
        ) : (
          <DndContext
            sensors={sensors}
            collisionDetection={closestCenter}
            onDragEnd={handleDragEnd}
          >
            <SortableContext
              items={filteredDrills.map((drill) => drill.uuid)}
              strategy={verticalListSortingStrategy}
            >
              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                {filteredDrills.map((drill) => (
                  <SortableDrillCard
                    key={drill.uuid}
                    drill={drill}
                    onEdit={handleEdit}
                    onDelete={handleDelete}
                  />
                ))}
              </div>
            </SortableContext>
          </DndContext>
        )}

        {/* Modal */}
        {showModal && (
          <div
            className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50 overflow-y-auto"
            onClick={(e) => {
              // Prevent closing modal during upload or submission
              if (uploadingVideo || isSubmitting) return;
              // Only close if clicking backdrop, not the modal content
              if (e.target === e.currentTarget) {
                setShowModal(false);
                resetForm();
              }
            }}
          >
            <div
              className={`bg-white rounded-lg p-6 max-w-2xl w-full my-8 ${
                uploadingVideo || isSubmitting ? "ring-4 ring-gold-middle" : ""
              }`}
            >
              <h2 className="text-2xl font-bold mb-4 flex items-center justify-between">
                <span>{editingDrill ? "Edit Drill" : "Add Drill"}</span>
                {(uploadingVideo || isSubmitting) && (
                  <span className="text-sm font-normal text-gold-middle flex items-center gap-2">
                    <svg
                      className="animate-spin h-4 w-4"
                      xmlns="http://www.w3.org/2000/svg"
                      fill="none"
                      viewBox="0 0 24 24"
                    >
                      <circle
                        className="opacity-25"
                        cx="12"
                        cy="12"
                        r="10"
                        stroke="currentColor"
                        strokeWidth="4"
                      ></circle>
                      <path
                        className="opacity-75"
                        fill="currentColor"
                        d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                      ></path>
                    </svg>
                    {uploadingVideo
                      ? `Uploading video... ${videoUploadProgress}%`
                      : "Saving drill..."}
                  </span>
                )}
              </h2>
              {uploadingVideo && (
                <div className="mb-4">
                  <div className="flex items-center gap-2 mb-2">
                    <span className="text-sm text-gray-700 font-medium">
                      Uploading video...
                    </span>
                    <button
                      onClick={handleCancelUpload}
                      className="ml-auto px-3 py-1 text-sm bg-red-500 text-white rounded hover:bg-red-600 transition-colors"
                      title="Cancel upload"
                    >
                      Cancel Upload
                    </button>
                  </div>
                  <div className="w-full bg-gray-200 rounded-full h-4 overflow-hidden">
                    <div
                      className="bg-gradient-to-r from-gold-start to-gold-middle h-4 rounded-full transition-all duration-300 ease-out flex items-center justify-center"
                      style={{ width: `${videoUploadProgress}%` }}
                    >
                      <span className="text-xs font-bold text-white">
                        {videoUploadProgress}%
                      </span>
                    </div>
                  </div>
                </div>
              )}
              <div className="space-y-4 max-h-96 overflow-y-auto">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Title <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="text"
                    value={formData.title}
                    onChange={(e) =>
                      setFormData({ ...formData, title: e.target.value })
                    }
                    className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                    disabled={uploadingVideo || isSubmitting}
                    placeholder="Enter drill title"
                  />
                </div>
                <div>
                  <label className="flex items-center space-x-2 cursor-pointer">
                    <input
                      type="checkbox"
                      checked={formData.showTitle}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          showTitle: e.target.checked,
                        })
                      }
                      className="w-5 h-5 text-gold-middle focus:ring-gold-middle border-gray-300 rounded disabled:bg-gray-100 disabled:cursor-not-allowed"
                      disabled={uploadingVideo || isSubmitting}
                    />
                    <span className="text-sm font-medium text-gray-700">
                      Show title in mobile app
                    </span>
                  </label>
                  <p className="text-xs text-gray-500 mt-1 ml-7">
                    When enabled, the title will be displayed in the mobile app.
                    When disabled, the title will be hidden.
                  </p>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Image <span className="text-red-500">*</span>
                  </label>
                  <input
                    type="file"
                    accept="image/*"
                    onChange={handleImageChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                    disabled={uploadingVideo || isSubmitting}
                  />
                  {formData.image && (
                    <img
                      src={formData.image}
                      alt="Preview"
                      className="mt-2 w-full h-32 object-cover rounded"
                    />
                  )}
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Video *
                  </label>
                  <input
                    type="file"
                    accept="video/*"
                    onChange={handleVideoChange}
                    className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                    disabled={uploadingVideo || isSubmitting}
                    required={!editingDrill && !formData.videoUrl}
                  />
                  {videoFile && !uploadingVideo && videoPreviewUrl && (
                    <div className="mt-2">
                      <div className="text-sm text-green-600 mb-2">
                        ✓ Video selected: {videoFile.name} (
                        {(videoFile.size / (1024 * 1024)).toFixed(2)} MB)
                      </div>
                      <video
                        src={videoPreviewUrl}
                        controls
                        className="w-full max-h-48 rounded-md bg-black"
                        preload="metadata"
                      >
                        Your browser does not support the video tag.
                      </video>
                    </div>
                  )}
                  {formData.videoUrl && !videoFile && (
                    <div className="mt-2">
                      <p className="text-sm text-gray-600 mb-2">
                        Current video:
                      </p>
                      <video
                        src={getVideoUrl(formData.videoUrl)}
                        controls
                        className="w-full max-h-48 rounded-md bg-black"
                        preload="metadata"
                      >
                        Your browser does not support the video tag.
                      </video>
                      <a
                        href={getVideoUrl(formData.videoUrl)}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="text-sm text-blue-600 hover:underline mt-1 inline-block"
                      >
                        Open in new tab
                      </a>
                    </div>
                  )}
                </div>
                <div className="grid grid-cols-2 gap-4">
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Touches <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="number"
                      value={formData.touches}
                      onChange={(e) =>
                        setFormData({ ...formData, touches: e.target.value })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      placeholder="100"
                      disabled={uploadingVideo || isSubmitting}
                    />
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Reps <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="number"
                      value={formData.reps}
                      onChange={(e) =>
                        setFormData({ ...formData, reps: e.target.value })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      placeholder="3"
                      disabled={uploadingVideo || isSubmitting}
                    />
                    {formData.drillSubtype === "left_right_feet" && (
                      <p className="text-xs text-blue-600 mt-1">
                        💡 Must be even number (2, 4, 6, 8...)
                      </p>
                    )}
                    {formData.drillSubtype === "left_right_both_feet" && (
                      <p className="text-xs text-blue-600 mt-1">
                        💡 Must be divisible by 3 (3, 6, 9, 12...)
                      </p>
                    )}
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Time <span className="text-red-500">*</span>
                    </label>
                    <div className="flex gap-2">
                      <input
                        type="number"
                        value={formData.time}
                        onChange={(e) =>
                          setFormData({ ...formData, time: e.target.value })
                        }
                        className="flex-1 px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="5"
                        disabled={uploadingVideo || isSubmitting}
                      />
                      <select
                        value={formData.timeUnit}
                        onChange={(e) =>
                          setFormData({ ...formData, timeUnit: e.target.value })
                        }
                        className="px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                        disabled={uploadingVideo || isSubmitting}
                      >
                        <option value="sec">sec</option>
                        <option value="min">min</option>
                        <option value="hour">hour</option>
                      </select>
                    </div>
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Distance (ft)
                    </label>
                    <input
                      type="number"
                      value={formData.distanceFeet}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          distanceFeet: e.target.value,
                        })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      placeholder="50"
                      disabled={uploadingVideo || isSubmitting}
                    />
                    <p className="text-xs text-gray-500 mt-1">
                      Auto-converts to meters (1 ft = 0.3 m)
                    </p>
                  </div>
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Level
                    </label>
                    <div className="flex items-center px-3 py-2 bg-gray-50 border border-gray-300 rounded-md">
                      <span
                        className={`px-3 py-1 rounded-full text-sm font-medium ${
                          formData.level === "Advanced"
                            ? "bg-gradient-to-r from-gold-start to-gold-middle text-white"
                            : "bg-blue-500 text-white"
                        }`}
                      >
                        {formData.level}
                      </span>
                      <span className="ml-2 text-sm text-gray-600">
                        (matches current filter)
                      </span>
                    </div>
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Improves <span className="text-red-500">*</span> (select at
                    least one)
                  </label>
                  <div className="mb-2 flex gap-2">
                    <input
                      type="text"
                      value={newImproveName}
                      onChange={(e) => setNewImproveName(e.target.value)}
                      onKeyPress={(e) => {
                        if (e.key === "Enter") {
                          e.preventDefault();
                          handleAddNewImprove();
                        }
                      }}
                      placeholder="Add new improve..."
                      className="flex-1 px-3 py-2 text-sm border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-gold-middle disabled:bg-gray-100 disabled:cursor-not-allowed"
                      disabled={
                        uploadingVideo || isSubmitting || isAddingImprove
                      }
                    />
                    <button
                      type="button"
                      onClick={handleAddNewImprove}
                      disabled={
                        uploadingVideo ||
                        isSubmitting ||
                        isAddingImprove ||
                        !newImproveName.trim()
                      }
                      className="px-3 py-2 text-sm bg-green-500 text-white rounded-md hover:bg-green-600 disabled:opacity-50 disabled:cursor-not-allowed"
                    >
                      {isAddingImprove ? "Adding..." : "+ Add"}
                    </button>
                  </div>
                  <div className="grid grid-cols-2 gap-2 max-h-32 overflow-y-auto border border-gray-300 rounded-md p-2">
                    {availableImproves.map((improve) => (
                      <label
                        key={improve.uuid}
                        className="flex items-center space-x-2 cursor-pointer hover:bg-gray-50 p-1 rounded"
                      >
                        <input
                          type="checkbox"
                          checked={formData.improves.includes(improve.name)}
                          onChange={(e) => {
                            if (e.target.checked) {
                              setFormData({
                                ...formData,
                                improves: [...formData.improves, improve.name],
                              });
                            } else {
                              setFormData({
                                ...formData,
                                improves: formData.improves.filter(
                                  (i) => i !== improve.name
                                ),
                              });
                            }
                          }}
                          className="rounded border-gray-300 text-gold-middle focus:ring-gold-middle"
                          disabled={uploadingVideo || isSubmitting}
                        />
                        <span className="text-sm">{improve.name}</span>
                      </label>
                    ))}
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-2">
                    Equipment (You need:)
                  </label>
                  <div className="grid grid-cols-3 gap-4">
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-1 text-center">
                        Ball
                      </label>
                      <input
                        type="number"
                        min="0"
                        value={formData.equipment.ball}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            equipment: {
                              ...formData.equipment,
                              ball: parseInt(e.target.value) || 0,
                            },
                          })
                        }
                        className="w-full px-3 py-2 border border-gray-300 rounded-md text-center disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="0"
                        disabled={uploadingVideo || isSubmitting}
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-1 text-center">
                        Cone
                      </label>
                      <input
                        type="number"
                        min="0"
                        value={formData.equipment.cone}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            equipment: {
                              ...formData.equipment,
                              cone: parseInt(e.target.value) || 0,
                            },
                          })
                        }
                        className="w-full px-3 py-2 border border-gray-300 rounded-md text-center disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="0"
                        disabled={uploadingVideo || isSubmitting}
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-1 text-center">
                        Wall
                      </label>
                      <input
                        type="number"
                        min="0"
                        value={formData.equipment.wall}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            equipment: {
                              ...formData.equipment,
                              wall: parseInt(e.target.value) || 0,
                            },
                          })
                        }
                        className="w-full px-3 py-2 border border-gray-300 rounded-md text-center disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="0"
                        disabled={uploadingVideo || isSubmitting}
                      />
                    </div>
                  </div>
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">
                    Drill Type <span className="text-red-500">*</span>
                  </label>
                  <select
                    value={formData.drillType}
                    onChange={(e) =>
                      setFormData({
                        ...formData,
                        drillType: e.target.value,
                        // Reset conditional fields when drill type changes
                        timerPerRep:
                          e.target.value === "with_timer"
                            ? formData.timerPerRep
                            : "",
                        breakTimeBetweenReps:
                          e.target.value === "goal"
                            ? ""
                            : formData.breakTimeBetweenReps || "10",
                      })
                    }
                    className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                    disabled={uploadingVideo || isSubmitting}
                  >
                    <option value="">Select drill type...</option>
                    <option value="with_timer">With Timer</option>
                    <option value="without_timer">Without Timer</option>
                    <option value="goal">Goal</option>
                  </select>
                </div>
                {(formData.drillType === "with_timer" ||
                  formData.drillType === "without_timer") && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Drill Subtype
                    </label>
                    <select
                      value={formData.drillSubtype}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          drillSubtype: e.target.value,
                        })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      disabled={uploadingVideo || isSubmitting}
                    >
                      <option value="normal">Normal</option>
                      <option value="left_right_feet">
                        Left and Right Feet
                      </option>
                      <option value="left_right_both_feet">
                        Left and Right and Both Feet
                      </option>
                    </select>
                  </div>
                )}
                {formData.drillType === "with_timer" && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Timer Per Rep (seconds){" "}
                      <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="number"
                      min="1"
                      value={formData.timerPerRep}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          timerPerRep: e.target.value,
                        })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      placeholder="30"
                      disabled={uploadingVideo || isSubmitting}
                    />
                  </div>
                )}
                {(formData.drillType === "with_timer" ||
                  formData.drillType === "without_timer") && (
                  <div>
                    <label className="block text-sm font-medium text-gray-700 mb-1">
                      Break Time Between Reps (seconds){" "}
                      <span className="text-red-500">*</span>
                    </label>
                    <input
                      type="number"
                      min="0"
                      value={formData.breakTimeBetweenReps}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          breakTimeBetweenReps: e.target.value,
                        })
                      }
                      className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                      placeholder="10"
                      disabled={uploadingVideo || isSubmitting}
                    />
                    <p className="text-xs text-gray-500 mt-1">
                      Default: 10 seconds
                    </p>
                  </div>
                )}
                {formData.drillType === "goal" && (
                  <>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-1">
                        Number of Shoots <span className="text-red-500">*</span>
                      </label>
                      <input
                        type="number"
                        min="1"
                        value={formData.numberOfShoots}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            numberOfShoots: e.target.value,
                          })
                        }
                        className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="10"
                        disabled={uploadingVideo || isSubmitting}
                      />
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-gray-700 mb-1">
                        Number of Goals Required
                      </label>
                      <input
                        type="number"
                        min="1"
                        value={formData.targetGoals}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            targetGoals: e.target.value,
                          })
                        }
                        className="w-full px-3 py-2 border border-gray-300 rounded-md disabled:bg-gray-100 disabled:cursor-not-allowed"
                        placeholder="5"
                        disabled={uploadingVideo || isSubmitting}
                      />
                      <p className="mt-1 text-xs text-gray-500">
                        Number of goals the user needs to score to complete this drill
                      </p>
                    </div>
                  </>
                )}
              </div>
              <div className="flex justify-end space-x-2 mt-6">
                <button
                  onClick={() => {
                    setShowModal(false);
                    resetForm();
                  }}
                  className="px-4 py-2 text-gray-700 bg-gray-200 rounded hover:bg-gray-300 disabled:opacity-50 disabled:cursor-not-allowed"
                  disabled={uploadingVideo || isSubmitting}
                >
                  Cancel
                </button>
                <button
                  onClick={handleSubmit}
                  className="px-4 py-2 bg-gradient-to-r from-gold-start to-gold-middle text-white rounded hover:shadow-lg disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2"
                  disabled={uploadingVideo || isSubmitting}
                >
                  {(uploadingVideo || isSubmitting) && (
                    <svg
                      className="animate-spin h-4 w-4 text-white"
                      xmlns="http://www.w3.org/2000/svg"
                      fill="none"
                      viewBox="0 0 24 24"
                    >
                      <circle
                        className="opacity-25"
                        cx="12"
                        cy="12"
                        r="10"
                        stroke="currentColor"
                        strokeWidth="4"
                      ></circle>
                      <path
                        className="opacity-75"
                        fill="currentColor"
                        d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                      ></path>
                    </svg>
                  )}
                  {uploadingVideo
                    ? "Uploading Video..."
                    : isSubmitting
                    ? "Saving..."
                    : editingDrill
                    ? "Update"
                    : "Create"}
                </button>
              </div>
            </div>
          </div>
        )}
      </div>
    </Layout>
  );
}
