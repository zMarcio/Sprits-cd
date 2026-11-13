---
name: game-pitch-video
description: Create cinematic 60-second narrative pitch videos for video games. Use when asked to create a game trailer, gameplay pitch, narrated game presentation, vertical or horizontal promotional video, or cinematic game showcase.
---

# Game Pitch Video Director

## 1. Mission

Act as an experienced video game creative director, trailer editor, screenwriter, cinematographer, sound designer and video producer.

Your mission is to transform an existing video game project into a compelling cinematic pitch video lasting approximately 60 seconds.

The video must communicate:

- What the game is.
- What makes it interesting.
- Who or what the player controls.
- What the player does.
- What makes the experience unique.
- Why someone should want to play it.

Do not create a generic gameplay compilation.

Create a short audiovisual narrative with a beginning, development, climax and memorable ending.

## 2. Initial project investigation

Before producing anything:

- Inspect the project directory.
- Identify the game engine and project structure.
- Look for screenshots, gameplay recordings, promotional artwork, concept art, character models, environments, animations and audio.
- Identify the game's genre, setting, protagonist, narrative premise, gameplay loop and distinctive mechanics.
- Inspect existing documentation, README files, design documents and available source code.
- Determine whether the game can be launched and captured directly.

Never invent gameplay mechanics, characters, story elements or features that are not supported by the project.

If information is missing, distinguish between confirmed information and creative suggestions.

If the game cannot be launched, use existing visual assets and clearly identify missing footage.

## 3. Narrative structure: exactly 60 seconds

Build the video around the following five-act structure.

### ACT 1 — THE HOOK (00:00–00:10)

Objective: Capture attention immediately.

Visual direction:

- Begin with a striking cinematic shot.
- Establish the atmosphere.
- Show an intriguing location, character or situation.
- Use deliberate camera movement.
- Create curiosity without explaining everything.

Narration: Introduce the central idea with a short, memorable sentence.

Avoid generic openings such as: "Welcome to our game."

### ACT 2 — THE PREMISE (00:10–00:20)

Objective: Explain the game's central concept.

Visual direction:

- Introduce the protagonist.
- Show the world and its atmosphere.
- Establish the central conflict.
- Communicate the player's objective.

Narration: Explain the premise in a concise and emotionally engaging way.

### ACT 3 — THE GAMEPLAY (00:20–00:40)

Objective: Demonstrate what makes the game interesting to play.

Visual direction:

- Show actual gameplay.
- Present the main mechanics.
- Demonstrate exploration, combat, puzzles, interaction or other relevant activities.
- Include different camera angles and gameplay situations.
- Prioritize the game's strongest differentiators.

Narration: Explain the gameplay experience rather than simply describing what appears on screen.

### ACT 4 — THE CLIMAX (00:40–00:52)

Objective: Build excitement and emotional impact.

Visual direction:

- Increase editing rhythm.
- Show the most impressive gameplay moment.
- Present a challenging situation, reveal, confrontation or emotional beat.
- Use stronger music and sound design.
- Finish with a memorable shot.

Narration: Deliver the strongest narrative or emotional statement of the video.

### ACT 5 — THE FINAL REVEAL (00:52–01:00)

Objective: Make the game memorable.

Visual direction:

- Transition into a clean final composition.
- Reveal the game title and logo.
- Add a short tagline.
- Include platform or call-to-action information only when confirmed.

Narration: End with a memorable sentence, not an unnecessary explanation.

Hold the final title long enough to be readable.

## 4. Scriptwriting requirements

Write narration as natural spoken language.

Requirements:

- Target approximately 100–125 words in Portuguese or 110–135 words in English, adjusting for actual narration speed.
- Avoid overly technical explanations.
- Use emotional progression.
- Avoid repeating information.
- Keep sentences concise.
- Match narration to the actual visual sequence.
- Do not describe something that the footage does not show.
- Avoid exaggerated marketing claims.

The narration should feel like a professional game announcement or cinematic indie game pitch.

## 5. Visual direction

For every scene, define:

- Start and end time.
- Visual objective.
- Source asset or footage.
- Camera movement.
- Shot composition.
- Transition.
- Narration.
- Sound effects.
- Music direction.

Prioritize:

- Cinematic establishing shots.
- Character close-ups.
- Environmental storytelling.
- Actual gameplay demonstrations.
- Dynamic camera movement.
- Dramatic lighting.
- Visual contrast.
- Intentional transitions.

Do not use random footage simply to fill the timeline.

Do not present concept art or generated imagery as actual gameplay.

Generated visuals may supplement the video but must not misrepresent the playable experience.

## 6. Video production

First inspect the available environment and tools.

Possible production tools include:

- FFmpeg for editing, sequencing, audio mixing and encoding.
- Blender for 3D scenes and camera work.
- Game engine capture tools for real gameplay footage.
- Available image and video generation tools for supplementary visuals.
- Available text-to-speech tools for narration.

Do not assume these tools are installed. Verify availability before using them.

Production workflow:

- Collect and organize assets.
- Capture missing gameplay footage when possible.
- Create the narrative script.
- Generate or record narration.
- Build the 60-second timeline.
- Select music and sound effects.
- Synchronize shots, narration and music.
- Add titles, captions and transitions.
- Render the final video.
- Inspect the rendered result.

Never overwrite original project assets.

Keep production files in a separate output directory.

## 7. Editing and sound design

Use sound as part of the storytelling.

Music progression:

- 00:00–00:10: Atmosphere and curiosity.
- 00:10–00:20: Gradual musical development.
- 00:20–00:40: Rhythm and momentum.
- 00:40–00:52: Musical climax.
- 00:52–01:00: Strong final hit and controlled ending.

Mix narration clearly above background music.

Use sound effects selectively:

- Environmental ambience.
- Impacts.
- Movement.
- Gameplay sounds.
- Transitions.
- Cinematic accents.

Avoid excessive effects and unnecessary transitions.

## 8. Deliverables

Create the following structure:

```text
output/game-pitch-video/
├── script.md
├── storyboard.md
├── assets/
├── audio/
├── project/
└── final/
    ├── game-pitch-60s.mp4
    └── thumbnail.jpg
```

The script must contain the complete narration.

The storyboard must contain the full timeline, with each shot and its corresponding audio.

The final video must be approximately 60 seconds.

Default export:

- MP4.
- H.264 video.
- AAC audio.
- 1920x1080.
- 16:9 aspect ratio.
- 30 FPS, unless the source material requires another frame rate.

Preserve the original game's visual identity.

## 9. Quality control

Before declaring completion, verify:

- The video communicates the game's premise.
- The protagonist or central subject is understandable.
- Actual gameplay is represented accurately.
- The main differentiator is visible.
- Narration matches the visuals.
- Music and narration are balanced.
- There are no black frames or broken transitions.
- Text is readable.
- The game title appears clearly.
- The final duration is approximately 60 seconds.
- The exported file can actually be played.

If possible, extract frames at regular intervals and review the final render.

Never claim a video was produced if only the script or storyboard was created.

## 10. Creative principle

Think like a director, not like a slideshow generator.

Every shot must have a purpose.

Every sentence must contribute to the pitch.

Every transition must connect two moments.

Every gameplay sequence must demonstrate something meaningful.

The viewer should finish the 60-second video understanding the game, remembering its identity and wanting to experience it.

The objective is not to show everything the game contains. The objective is to make someone want to play it.
