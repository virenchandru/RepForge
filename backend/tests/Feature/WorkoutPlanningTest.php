<?php

namespace Tests\Feature;

use App\Models\User;
use App\Models\WorkoutTemplate;
use Illuminate\Foundation\Testing\LazilyRefreshDatabase;
use Tests\TestCase;

class WorkoutPlanningTest extends TestCase
{
    use LazilyRefreshDatabase;

    public function test_user_can_manage_and_duplicate_ordered_templates(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test-token')->plainTextToken;
        $payload = [
            'name' => 'Push day',
            'description' => 'Upper body push',
            'exercises' => [
                [
                    'exercise_name' => 'Bench Press',
                    'target_sets' => 4,
                    'target_reps' => 8,
                    'target_weight_kg' => 40,
                ],
                [
                    'exercise_name' => 'Overhead Press',
                    'target_sets' => 3,
                    'target_reps' => 10,
                    'target_weight_kg' => null,
                ],
            ],
        ];

        $created = $this->withToken($token)
            ->postJson('/api/workout-templates', $payload)
            ->assertCreated()
            ->assertJsonPath('data.name', 'Push day')
            ->assertJsonPath('data.exercises.0.position', 1)
            ->assertJsonPath('data.exercises.1.exercise_name', 'Overhead Press');
        $templateId = $created->json('data.id');

        $this->withToken($token)
            ->postJson("/api/workout-templates/$templateId/duplicate")
            ->assertCreated()
            ->assertJsonPath('data.name', 'Push day (Copy)')
            ->assertJsonCount(2, 'data.exercises');

        $payload['name'] = 'Push day revised';
        $payload['exercises'] = array_reverse($payload['exercises']);
        $this->withToken($token)
            ->putJson("/api/workout-templates/$templateId", $payload)
            ->assertOk()
            ->assertJsonPath('data.name', 'Push day revised')
            ->assertJsonPath('data.exercises.0.exercise_name', 'Overhead Press');

        $this->withToken($token)
            ->getJson('/api/workout-templates')
            ->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_templates_are_private_and_require_valid_exercises(): void
    {
        $owner = User::factory()->create();
        $otherUser = User::factory()->create();
        $template = $owner->workoutTemplates()->create(['name' => 'Leg day']);
        $otherToken = $otherUser->createToken('other')->plainTextToken;

        $this->withToken($otherToken)
            ->getJson("/api/workout-templates/{$template->id}")
            ->assertNotFound();

        $this->withToken($owner->createToken('owner')->plainTextToken)
            ->postJson('/api/workout-templates', [
                'name' => 'Empty template',
                'exercises' => [],
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['exercises']);
    }

    public function test_user_can_adopt_customize_and_activate_training_programs(): void
    {
        $user = User::factory()->create();
        $otherUser = User::factory()->create();
        $token = $user->createToken('test-token')->plainTextToken;
        $template = $user->workoutTemplates()->create(['name' => 'Upper']);
        $otherTemplate = $otherUser->workoutTemplates()->create(['name' => 'Private']);

        $schedule = [
            ['day' => 1, 'label' => 'Upper body', 'template_id' => $template->id],
            ['day' => 4, 'label' => 'Upper body', 'template_id' => $template->id],
        ];
        $this->withToken($token)
            ->postJson('/api/training-programs', [
                'program_key' => 'upper_lower',
                'schedule' => $schedule,
            ])
            ->assertCreated()
            ->assertJsonPath('data.program_key', 'upper_lower')
            ->assertJsonPath('data.is_active', true);

        $this->withToken($token)
            ->postJson('/api/training-programs', [
                'program_key' => 'full_body',
                'schedule' => [
                    ['day' => 2, 'label' => 'Full body', 'template_id' => null],
                ],
            ])
            ->assertCreated()
            ->assertJsonPath('data.is_active', true);

        $this->assertDatabaseHas('user_training_programs', [
            'user_id' => $user->id,
            'program_key' => 'upper_lower',
            'is_active' => false,
        ]);

        $program = $user->trainingPrograms()
            ->where('program_key', 'upper_lower')
            ->firstOrFail();
        $this->withToken($token)
            ->patchJson("/api/training-programs/{$program->id}", [
                'schedule' => [
                    ['day' => 2, 'label' => 'Lower body', 'template_id' => $otherTemplate->id],
                ],
            ])
            ->assertUnprocessable();

        $this->withToken($token)
            ->patchJson("/api/training-programs/{$program->id}", [
                'schedule' => [
                    ['day' => 2, 'label' => 'Lower body', 'template_id' => $template->id],
                ],
                'is_active' => true,
            ])
            ->assertOk()
            ->assertJsonPath('data.is_active', true)
            ->assertJsonPath('data.schedule.0.template_id', $template->id);

        $this->withToken($token)
            ->getJson('/api/training-programs')
            ->assertOk()
            ->assertJsonCount(2, 'data');
    }

    public function test_program_schedules_reject_duplicate_weekdays_and_unknown_programs(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test-token')->plainTextToken;

        $this->withToken($token)
            ->postJson('/api/training-programs', [
                'program_key' => 'not_a_program',
                'schedule' => [['day' => 1, 'label' => 'Workout']],
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['program_key']);

        $this->withToken($token)
            ->postJson('/api/training-programs', [
                'program_key' => 'upper_lower',
                'schedule' => [
                    ['day' => 1, 'label' => 'Upper'],
                    ['day' => 1, 'label' => 'Lower'],
                ],
            ])
            ->assertUnprocessable();
    }

    public function test_deleting_a_template_clears_program_schedule_references(): void
    {
        $user = User::factory()->create();
        $template = $user->workoutTemplates()->create(['name' => 'Upper']);
        $program = $user->trainingPrograms()->create([
            'program_key' => 'upper_lower',
            'schedule' => [['day' => 1, 'label' => 'Upper', 'template_id' => $template->id]],
            'is_active' => true,
            'starts_on' => now()->toDateString(),
        ]);
        $token = $user->createToken('test-token')->plainTextToken;

        $this->withToken($token)
            ->deleteJson("/api/workout-templates/{$template->id}")
            ->assertOk();

        $this->assertDatabaseMissing('workout_templates', ['id' => $template->id]);
        $this->assertSame(
            [['day' => 1, 'label' => 'Upper', 'template_id' => null]],
            $program->fresh()->schedule,
        );
    }
}
