<?php

namespace App\Http\Controllers;

use App\Models\WorkoutTemplate;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class WorkoutTemplateController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $templates = $request->user()
            ->workoutTemplates()
            ->with('exercises')
            ->orderBy('name')
            ->get();

        return response()->json(['data' => $templates]);
    }

    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate($this->rules());
        $template = DB::transaction(function () use ($request, $validated) {
            $template = $request->user()->workoutTemplates()->create([
                'name' => $validated['name'],
                'description' => $validated['description'] ?? null,
            ]);
            $this->replaceExercises($template, $validated['exercises']);

            return $template->load('exercises');
        });

        return response()->json(['data' => $template], 201);
    }

    public function show(Request $request, int $templateId): JsonResponse
    {
        $template = $request->user()
            ->workoutTemplates()
            ->with('exercises')
            ->findOrFail($templateId);

        return response()->json(['data' => $template]);
    }

    public function update(Request $request, int $templateId): JsonResponse
    {
        $validated = $request->validate($this->rules());
        $template = $request->user()->workoutTemplates()->findOrFail($templateId);
        DB::transaction(function () use ($template, $validated): void {
            $template->update([
                'name' => $validated['name'],
                'description' => $validated['description'] ?? null,
            ]);
            $this->replaceExercises($template, $validated['exercises']);
        });

        return response()->json([
            'data' => $template->fresh()->load('exercises'),
        ]);
    }

    public function destroy(Request $request, int $templateId): JsonResponse
    {
        $template = $request->user()->workoutTemplates()->findOrFail($templateId);
        DB::transaction(function () use ($request, $template): void {
            $programs = $request->user()->trainingPrograms()->get();
            foreach ($programs as $program) {
                $program->schedule = collect($program->schedule)
                    ->map(function (array $day) use ($template): array {
                        if (($day['template_id'] ?? null) === $template->id) {
                            $day['template_id'] = null;
                        }
                        return $day;
                    })
                    ->all();
                $program->save();
            }
            $template->delete();
        });

        return response()->json(['message' => 'Workout template deleted.']);
    }

    public function duplicate(Request $request, int $templateId): JsonResponse
    {
        $source = $request->user()
            ->workoutTemplates()
            ->with('exercises')
            ->findOrFail($templateId);

        $copy = DB::transaction(function () use ($request, $source) {
            $copy = $request->user()->workoutTemplates()->create([
                'name' => mb_substr($source->name.' (Copy)', 0, 120),
                'description' => $source->description,
            ]);
            foreach ($source->exercises as $exercise) {
                $copy->exercises()->create([
                    'position' => $exercise->position,
                    'exercise_name' => $exercise->exercise_name,
                    'target_sets' => $exercise->target_sets,
                    'target_reps' => $exercise->target_reps,
                    'target_weight_kg' => $exercise->target_weight_kg,
                ]);
            }

            return $copy->load('exercises');
        });

        return response()->json(['data' => $copy], 201);
    }

    /**
     * @return array<string, array<int, string>>
     */
    private function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:120'],
            'description' => ['nullable', 'string', 'max:2000'],
            'exercises' => ['required', 'array', 'min:1', 'max:100'],
            'exercises.*.exercise_name' => ['required', 'string', 'max:120'],
            'exercises.*.target_sets' => ['required', 'integer', 'min:1', 'max:100'],
            'exercises.*.target_reps' => ['required', 'integer', 'min:1', 'max:1000'],
            'exercises.*.target_weight_kg' => ['nullable', 'numeric', 'min:0', 'max:999999.99'],
        ];
    }

    /**
     * @param  list<array{exercise_name: string, target_sets: int, target_reps: int, target_weight_kg?: float|null}>  $exercises
     */
    private function replaceExercises(WorkoutTemplate $template, array $exercises): void
    {
        $template->exercises()->delete();
        foreach ($exercises as $position => $exercise) {
            $template->exercises()->create([
                'position' => $position + 1,
                'exercise_name' => $exercise['exercise_name'],
                'target_sets' => $exercise['target_sets'],
                'target_reps' => $exercise['target_reps'],
                'target_weight_kg' => $exercise['target_weight_kg'] ?? null,
            ]);
        }
    }
}
