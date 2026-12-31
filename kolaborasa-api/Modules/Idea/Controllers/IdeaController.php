<?php

namespace Modules\Idea\Controllers;

use App\Http\Controllers\Controller;
use Modules\Idea\Models\Idea;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\BinaryFileResponse;

class IdeaController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 9), 1), 50);

        $currentUser = $request->user();

        $query = Idea::query()
            ->with(['category:id,name,slug', 'user:id,name'])
            ->withLikeInfo($currentUser)
            ->latest();

        if ($location = trim((string) $request->query('location', ''))) {
            $query->where('location', 'like', "%{$location}%");
        }

        if ($categoryId = $request->query('category_id')) {
            $query->where('category_id', (int) $categoryId);
        }

        if ($search = trim((string) $request->query('search', ''))) {
            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                    ->orWhere('summary', 'like', "%{$search}%")
                    ->orWhere('location', 'like', "%{$search}%");
            });
        }

        $paginator = $query->paginate($perPage);

        $items = collect($paginator->items())
            ->map(fn (Idea $idea) => $idea->toApiArray($currentUser))
            ->values();

        return response()->json([
            'data' => $items,
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ],
        ]);
    }

    public function latest(Request $request): JsonResponse
    {
        $limit = min(max((int) $request->query('limit', 6), 1), 20);
        $currentUser = $request->user();

        $ideas = Idea::query()
            ->with(['category:id,name,slug', 'user:id,name'])
            ->withLikeInfo($currentUser)
            ->latest()
            ->limit($limit)
            ->get()
            ->map(fn (Idea $idea) => $idea->toApiArray($currentUser))
            ->values();

        return response()->json([
            'data' => $ideas,
        ]);
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $currentUser = $request->user();

        $idea = Idea::query()
            ->with(['category:id,name,slug', 'user:id,name'])
            ->withLikeInfo($currentUser)
            ->find($id);

        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        return response()->json([
            'data' => $idea->toApiArray($currentUser),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'location' => ['required', 'string', 'max:255'],
            'summary' => ['required', 'string', 'max:2000'],
            'image' => ['required', 'image', 'mimes:jpg,jpeg,png', 'max:2048'],
            'document' => ['required', 'file', 'mimes:pdf', 'max:5120'],
        ]);

        $imagePath = $request->file('image')->store('ideas/images', 'public');
        $documentPath = $request->file('document')->store('ideas/documents', 'public');

        $idea = Idea::create([
            'user_id' => $request->user()->id,
            'category_id' => $validated['category_id'],
            'title' => $validated['title'],
            'location' => $validated['location'],
            'summary' => $validated['summary'],
            'image_path' => $imagePath,
            'document_path' => $documentPath,
            'status' => 'Diajukan',
        ]);

        $idea->load(['category:id,name,slug', 'user:id,name']);
        $idea->loadCount('likes');
        $idea->is_liked = false;

        return response()->json([
            'message' => 'Ide berhasil diajukan.',
            'data' => $idea->toApiArray($request->user()),
        ], 201);
    }

    public function update(Request $request, int $id): JsonResponse
    {
        $idea = Idea::find($id);
        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        if (! $idea->canEdit($request->user())) {
            return response()->json(['message' => 'Anda tidak memiliki izin mengubah ide ini.'], 403);
        }

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'category_id' => ['required', 'integer', 'exists:categories,id'],
            'location' => ['required', 'string', 'max:255'],
            'summary' => ['required', 'string', 'max:2000'],
            'image' => ['nullable', 'image', 'mimes:jpg,jpeg,png', 'max:2048'],
            'document' => ['nullable', 'file', 'mimes:pdf', 'max:5120'],
        ]);

        $data = [
            'category_id' => $validated['category_id'],
            'title' => $validated['title'],
            'location' => $validated['location'],
            'summary' => $validated['summary'],
        ];

        if ($request->hasFile('image')) {
            $newImagePath = $request->file('image')->store('ideas/images', 'public');
            $this->deletePublicFile($idea->image_path);
            $data['image_path'] = $newImagePath;
        }

        if ($request->hasFile('document')) {
            $newDocPath = $request->file('document')->store('ideas/documents', 'public');
            $this->deletePublicFile($idea->document_path);
            $data['document_path'] = $newDocPath;
        }

        $idea->update($data);
        $currentUser = $request->user();
        $idea->load(['category:id,name,slug', 'user:id,name']);
        $idea->loadCount('likes');
        $idea->is_liked = $currentUser
            ? $idea->likes()->where('user_id', $currentUser->id)->exists()
            : false;

        return response()->json([
            'message' => 'Ide berhasil diperbarui.',
            'data' => $idea->toApiArray($currentUser),
        ]);
    }

    public function updateStatus(Request $request, int $id): JsonResponse
    {
        if ($request->user()->role !== 'admin') {
            return response()->json(['message' => 'Hanya admin yang dapat mengubah status ide.'], 403);
        }

        $idea = Idea::find($id);
        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        $validated = $request->validate([
            'status' => ['required', 'string', Rule::in(Idea::STATUSES)],
        ]);

        $idea->update(['status' => $validated['status']]);

        return response()->json([
            'message' => 'Status ide berhasil diperbarui.',
            'data' => [
                'id' => $idea->id,
                'status' => $idea->status,
            ],
        ]);
    }

    public function destroy(Request $request, int $id): JsonResponse
    {
        $idea = Idea::find($id);
        if (! $idea) {
            return response()->json(['message' => 'Ide tidak ditemukan.'], 404);
        }

        if (! $idea->canDelete($request->user())) {
            return response()->json(['message' => 'Anda tidak memiliki izin menghapus ide ini.'], 403);
        }

        $this->deletePublicFile($idea->image_path);
        $this->deletePublicFile($idea->document_path);
        $idea->delete();

        return response()->json([
            'message' => 'Ide berhasil dihapus.',
        ]);
    }

    public function document(Request $request, int $id): BinaryFileResponse|JsonResponse
    {
        $idea = Idea::find($id);
        if (! $idea || ! Storage::disk('public')->exists($idea->document_path)) {
            return response()->json(['message' => 'Dokumen PDF tidak ditemukan.'], 404);
        }

        $fullPath = Storage::disk('public')->path($idea->document_path);
        $filename = str($idea->title)->slug()->append('.pdf')->toString();

        if ($request->boolean('download')) {
            return response()->download($fullPath, $filename, [
                'Content-Type' => 'application/pdf',
            ]);
        }

        return response()->file($fullPath, [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'inline; filename="' . $filename . '"',
        ]);
    }

    private function deletePublicFile(?string $path): void
    {
        if ($path && Storage::disk('public')->exists($path)) {
            Storage::disk('public')->delete($path);
        }
    }
}
