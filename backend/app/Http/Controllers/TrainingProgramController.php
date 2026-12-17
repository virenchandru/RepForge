<?php

namespace App\Http\Controllers;

use App\Models\UserTrainingProgram;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class TrainingProgramController extends Controller
{
    private const PROGRAM_KEYS = [
        'push_pull_legs',
        'upper_lower',
        'arnold_split',
        'bro_split',
        'full_body',
        'phul',
    ];

    public function index(Request $request): JsonResponse
    {
        $programs = $request->user()
            ->trainingPrograms()
            ->orderByDesc('is_active')
            ->orderByDesc('updated_at')
            ->get();

        return response()->json(['data' => $programs]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'program_key' => ['required', 'string', Rule::in(self::PROGRAM_KEYS)],
            'schedule' => ['required', 'array', 'min:1', 'max:7'],
            'schedule.*.day' => ['required', 'integer', 'between:1,7'],
            'schedule.*.label' => ['required', 'string', 'max:120'],
            'schedule.*.template_id' => ['nullable', 'integer'],
            'starts_on' => ['nullable', 'date'],
        ]);
        $this->ensureOwnedTemplates($request, $validated['schedule']);

        $program = DB::transaction(function () use ($request, $validated) {
            $request->user()->trainingPrograms()->where('is_active', true)
                ->update(['is_active' => false]);

            return $request->user()->trainingPrograms()->updateOrCreate(
                ['program_key' => $validated['program_key']],
                [
                    'schedule' => $validated['schedule'],
                    'is_active' => true,
                    'starts_on' => $validated['starts_on'] ?? today(),
                ],
            );
        });

        return response()->json(['data' => $program], 201);
    }

    public function update(Request $request, int $programId): JsonResponse
    {
        $program = $request->user()->trainingPrograms()->findOrFail($programId);
        $validated = $request->validate([
            'schedule' => ['sometimes', 'required', 'array', 'min:1', 'max:7'],
            'schedule.*.day' => ['required_with:schedule', 'integer', 'between:1,7'],
            'schedule.*.label' => ['required_with:schedule', 'string', 'max:120'],
            'schedule.*.template_id' => ['nullable', 'integer'],
            'is_active' => ['sometimes', 'boolean'],
        ]);
        if (isset($validated['schedule'])) {
            $this->ensureOwnedTemplates($request, $validated['schedule']);
        }
        if (($validated['is_active'] ?? false) === true) {
            $request->user()->trainingPrograms()
                ->where('is_active', true)
                ->where('id', '!=', $program->id)
                ->update(['is_active' => false]);
        }
        $program->fill($validated)->save();

        return response()->json(['data' => $program->fresh()]);
    }

    private function ensureOwnedTemplates(Request $request, array $schedule): void
    {
        $days = collect($schedule)->pluck('day');
        if ($days->unique()->count() !== $days->count()) {
            abort(422, 'A schedule cannot contain duplicate training days.');
        }
        $templateIds = collect($schedule)
            ->pluck('template_id')
            ->filter()
            ->unique();
        if ($templateIds->isEmpty()) {
            return;
        }

        $ownedCount = $request->user()->workoutTemplates()
            ->whereIn('id', $templateIds)
            ->count();
        if ($ownedCount !== $templateIds->count()) {
            abort(422, 'The schedule contains a template you do not own.');
        }
    }
}
