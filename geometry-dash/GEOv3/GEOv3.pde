import processing.serial.*;

import processing.sound.*;

SoundFile music;

Serial myPort;

//ATTEMPTS CODE: 

int flyingInvincibleFrames = 30;

int attempt = 0;
float doorX = 8600;

float doorWidth = 80;
float doorHeight = 700;


float[] boxOffsetsX = {200, 400, 600};
float[] boxYs = {352, 384, 304};
float boxSize = 60;

String inputString = "";
int potValue;
boolean startPressed = false;
boolean jumpPressed = false;


PImage bg;
PImage flyingBg;
PImage introImage;
boolean showIntro = true;
int introFrameCount = 0;
int introDurationFrames = 180;

float distanceTraveled = 0;
float totalGameDistance = 8600;
float progress = 0;
int flyingCounter = 0;
int flyingDurationFrames = 10000;
boolean gameWon = false;

float playerX = 100;
float playerY;
float playerSize = 40;
float velocityY = 0;
float gravity = 20;
float jumpForce = -80;
boolean isJumping = false;
boolean gameStarted = false;

float floorY = 520;
float gameSpeed = 25;

float obstacleX;
float obstacleWidth = 60;
int spikeCount = 0;
boolean flyingJustStarted = false;
int flyingStartDelayFrames = 30;

boolean flyingMode = false;
float doorY = height - 100;

void setup() {
  size(917, 704);
  bg = loadImage("BACKGROUND.png");
  flyingBg = loadImage("BACKGROUND2.png");
  introImage = loadImage("INTRO.jpeg");
  music = new SoundFile(this, "MUSIC.mp3");


  try {
    myPort = new Serial(this, "/dev/cu.usbmodem101", 9600);
    myPort.bufferUntil('\n');
  } catch (Exception e) {
    println("Serial port error:", e);
  }

  resetGame();
}


void draw() {
  
  
    if (showIntro) {
    background(0);
    image(introImage, 0, 0, width, height);
    introFrameCount++;

    // After introDurationFrames frames, stop showing intro
    if (introFrameCount > introDurationFrames) {
      showIntro = false;
    }
    return;  // skip the rest until intro is done
  }
  // Show win screen
  if (gameWon) {
    background(0, 150, 0);
    fill(255);
    textSize(48);
    textAlign(CENTER, CENTER);
    text("You Won", width / 2, height / 2 - 40);
    textSize(24);
    text("restart", width / 2, height / 2 + 40);
    text("Final Progress: 100%", width / 2, height / 2 + 80);
    return;
  }

  // Show start screen if not started
  if (!gameStarted) {
    background(0);
    fill(255);
    textSize(32);
    textAlign(CENTER);
    text("Press start", width / 2, height / 2);
    return;
  }

  // Show background
  if (flyingMode) {
    image(flyingBg, 0, 0, width, height);
  } else {
    image(bg, 0, 0, width, height);
  }

  // Update logic
  
 if (flyingMode) {
    updateFlyingPlayer();
    flyingCounter++;
    if (distanceTraveled >= totalGameDistance) {
      gameWon = true;
      gameStarted = false;
      
    }
  } else {
    updatePlayer();
  }

  // Common game logic
  distanceTraveled += gameSpeed; 
  updateObstacle();
  checkCollisions();
  progress = map(distanceTraveled, 0, totalGameDistance, 0, 100);
  progress = constrain(progress, 0, 100);

  // Draw visuals
  drawPlayer();
  drawObstacle();
  drawDoor();

  // Draw progress
  fill(255);
  textSize(24);
  textAlign(LEFT, TOP);
  text("PROGRESS: " + int(progress) + "%", 20, 20);
}


void drawDoor() {
  float doorScreenX = doorX - distanceTraveled;
  if (doorScreenX + doorWidth < 0 || doorScreenX > width) {
    // Door off screen, skip drawing
    return;
  }
  fill(144, 238, 144);  // brown color
  rect(doorScreenX, doorY, doorWidth, doorHeight);
  fill(255);
  textSize(20);
  textAlign(CENTER, CENTER);

}

  
 
 void serialEvent(Serial p) {
   if (showIntro && startPressed) {
  showIntro = false;
  gameStarted = false;  // so it goes to "Press start" screen next
}
  inputString = p.readString().trim();
  String[] parts = split(inputString, ",");
  if (parts.length == 3) {
    potValue = int(trim(parts[0]));
    startPressed = trim(parts[1]).equals("PRESSED");
    jumpPressed = trim(parts[2]).equals("PRESSED");

  if (gameWon && startPressed) {
  resetGame();
  gameStarted = true;
  music.stop();   // Stop just in case it's playing
  music.play();   // Play from beginning
} else if (startPressed && !gameStarted) {
  resetGame();
  gameStarted = true;
  music.stop();
  music.play();
}

    if (jumpPressed && !isJumping && gameStarted && !flyingMode) {
      velocityY = jumpForce;
      isJumping = true;
    }
  }
}


void resetGame() {
  playerY = floorY - playerSize;
  velocityY = 0;
  obstacleX = width + 200;
  spikeCount = 0;
  isJumping = false;
  flyingMode = false;
  flyingCounter = 0;
  gameWon = false;
  distanceTraveled = 0;
  progress = 0;
}



void updatePlayer() {
  velocityY += gravity;
  playerY += velocityY;

  if (playerY + playerSize >= floorY) {
    playerY = floorY - playerSize;
    velocityY = 0;
    isJumping = false;
  }
}

void updateFlyingPlayer() {
 
  float flyRange = height - playerSize;
playerY = map(potValue, 0, 1023, 0, flyRange);
}
void drawPlayer() {
  if (flyingMode) {
    fill(255, 255, 0);
  } else {
    fill(50, 200, 255);
  }
  rect(playerX, playerY, playerSize, playerSize);
}

void updateObstacle() {
  obstacleX -= gameSpeed;

  if (obstacleX + obstacleWidth < 0) {
    obstacleX = width + 200;
    spikeCount++;
  }
}

void drawObstacle() {
  if (flyingMode) {
    int clusters = 5;
    int spikesPerClusterCeiling = 10;
    int spikesPerClusterFloor = 7;
    float spikeWidth = 100;
    float spikeHeight = 200;
    float clusterSpacing = 300;
    float spikeSpacing = spikeWidth * 0.8;

    // Draw spike clusters
    for (int i = 0; i < clusters; i++) {
      float clusterX = obstacleX + i * clusterSpacing;
      int spikesInCluster = (i % 2 == 0) ? spikesPerClusterCeiling : spikesPerClusterFloor;

      for (int j = 0; j < spikesInCluster; j++) {
        float spikeX = clusterX + j * spikeSpacing;

        if (i % 2 == 0) {
          // Ceiling spikes (pointing down from top)
          fill(255, 0, 0);
          noStroke();
          triangle(spikeX, 0, spikeX + spikeWidth, 0, spikeX + spikeWidth / 2, spikeHeight);
        } else {
          // Floor spikes (pointing up from bottom)
          fill(255, 0, 0);
          noStroke();
          triangle(spikeX, height, spikeX + spikeWidth, height, spikeX + spikeWidth / 2, height - spikeHeight);
        }
      }
    }

    // Draw floating boxes
    fill(0);
    noStroke();
    for (int i = 0; i < boxOffsetsX.length; i++) {
      float boxX = obstacleX + boxOffsetsX[i];
      float boxY = boxYs[i];
      rect(boxX, boxY, boxSize, boxSize);
    }

    // Update obstacle width
    obstacleWidth = clusters * clusterSpacing + spikesPerClusterFloor * spikeSpacing;



  } else if (spikeCount == 2) {
    // Red spike
    float spikeWidth = 60;
    float spikeHeight = 60;
    float spikeX = obstacleX;
    float spikeY = floorY;
    fill(255, 0, 0);
    triangle(spikeX, spikeY, spikeX + spikeWidth, spikeY, spikeX + spikeWidth / 2, spikeY - spikeHeight);

    // 3 black blocks
    float blockSpacing = 15;
    float blockWidth = 60;
    float[] heights = {80, 120, 160};
    float startX = spikeX + spikeWidth + 15;

    for (int i = 0; i < 3; i++) {
      float h = heights[i];
      float x = startX + i * (blockWidth + blockSpacing);
      float y = floorY - h;
      fill(0);
      rect(x, y, blockWidth, h);
    }

    // Long black block
    float longBlockX = startX + 3 * (blockWidth + blockSpacing) + 30;
    float longBlockY = floorY - 100;
    float longBlockWidth = 600;
    float longBlockHeight = 100;
    fill(0);
    rect(longBlockX, longBlockY, longBlockWidth, longBlockHeight);

    // Portal
    float portalX = longBlockX + longBlockWidth + 30;
    fill(0, 255, 255);
    rect(portalX, 0, 40, height);

    // Label
    fill(0);
    textSize(20);
    textAlign(LEFT, CENTER);
    text("Flying World", portalX + 50, height / 2);

    obstacleWidth = portalX + 40 - obstacleX + 100;

  } else {
    fill(0);
    triangle(obstacleX, floorY, obstacleX + 60, floorY, obstacleX + 30, floorY - 60);
    obstacleWidth = 60;
  }
}

void checkCollisions() {
  if (flyingMode && flyingCounter < flyingInvincibleFrames) {
    return;
  }
  float doorScreenX = doorX - distanceTraveled;

  if (flyingMode) {
    // Match spike pattern used in drawObstacle
    int clusters = 5;
    int spikesPerClusterCeiling = 10;
    int spikesPerClusterFloor = 7;
    float spikeWidth = 100;
    float spikeHeight = 200;
    float clusterSpacing = 300;
    float spikeSpacing = spikeWidth * 0.8;
    float buffer = 20;  // Match the visual collision buffer

    for (int i = 0; i < clusters; i++) {
      float clusterX = obstacleX + i * clusterSpacing;
      int spikesInCluster = (i % 2 == 0) ? spikesPerClusterCeiling : spikesPerClusterFloor;

      for (int j = 0; j < spikesInCluster; j++) {
        float spikeX = clusterX + j * spikeSpacing;

        if (i % 2 == 0) {
          // Ceiling spike collision
          if (playerX + playerSize > spikeX &&
              playerX < spikeX + spikeWidth &&
              playerY < spikeHeight - buffer) {
            gameOver();
            return;
          }
        } else {
          // Floor spike collision
          if (playerX + playerSize > spikeX &&
              playerX < spikeX + spikeWidth &&
              playerY + playerSize > height - (spikeHeight - buffer)) {
            gameOver();
            return;
          }
        }
      }
    }

    // Check flying box collisions
    for (int i = 0; i < boxOffsetsX.length; i++) {
      float boxX = obstacleX + boxOffsetsX[i];
      float boxY = boxYs[i];
      if (rectRectCollision(playerX, playerY, playerSize, playerSize, boxX, boxY, boxSize, boxSize)) {
        gameOver();
        return;
      }
    }

    return;
  }

  // NON-FLYING MODE COLLISIONS
  if (spikeCount == 2) {
    if (checkSpikeCollision() || checkBlockCollision() || checkLongBlockCollision()) {
      gameOver();
      return;
    }
    checkPortalCollision();
  } else {
    // Normal spike collision
    if (playerX + playerSize > obstacleX &&
        playerX < obstacleX + 60 &&
        playerY + playerSize > floorY - 60) {
      gameOver();
      return;
    }
  }
}

void gameOver() {
  gameStarted = false;
  music.stop();
 
}

// Axis-Aligned Bounding Box collision check
boolean rectRectCollision(float x1, float y1, float w1, float h1, float x2, float y2, float w2, float h2) {
  return x1 < x2 + w2 && x1 + w1 > x2 && y1 < y2 + h2 && y1 + h1 > y2;
}

boolean checkSpikeCollision() {
  float spikeWidth = 60;
  float spikeHeight = 60;
  float spikeX = obstacleX;
  return rectRectCollision(playerX, playerY, playerSize, playerSize,
                           spikeX, floorY - spikeHeight, spikeWidth, spikeHeight);
}

boolean checkBlockCollision() {
  float blockSpacing = 15;
  float blockWidth = 60;
  float[] heights = {80, 120, 160};
  float startX = obstacleX + 60 + 15; // spikeWidth + 15

  for (int i = 0; i < 3; i++) {
    float h = heights[i];
    float x = startX + i * (blockWidth + blockSpacing);
    float y = floorY - h;

    // Player standing on top check
    boolean withinX = playerX + playerSize > x && playerX < x + blockWidth;
    boolean falling = velocityY >= 0;
    boolean hittingTop = playerY + playerSize > y && playerY + playerSize < y + 25;

    if (withinX && falling && hittingTop) {
      playerY = y - playerSize;
      velocityY = 0;
      isJumping = false;
      return false; // no death here, safe landing
    }

    if (rectRectCollision(playerX, playerY, playerSize, playerSize, x, y, blockWidth, h)) {
      return true;  // collision = death
    }
  }
  return false;
}

boolean checkLongBlockCollision() {
  float blockSpacing = 15;
  float blockWidth = 60;
  float[] heights = {80, 120, 160};
  float startX = obstacleX + 60 + 15; // spikeWidth + 15
  float longBlockX = startX + 3 * (blockWidth + blockSpacing) + 30;
  float longBlockY = floorY - 100;
  float longBlockWidth = 600;
  float longBlockHeight = 100;

  boolean withinX = playerX + playerSize > longBlockX && playerX < longBlockX + longBlockWidth;
  boolean falling = velocityY >= 0;
  boolean hittingTop = playerY + playerSize > longBlockY && playerY + playerSize < longBlockY + 25;

  if (withinX && falling && hittingTop) {
    playerY = longBlockY - playerSize;
    velocityY = 0;
    isJumping = false;
    return false; // safe landing
  }

  return rectRectCollision(playerX, playerY, playerSize, playerSize,
                           longBlockX, longBlockY, longBlockWidth, longBlockHeight);
}

void checkPortalCollision() {
  float blockSpacing = 15;
  float blockWidth = 60;
  float[] heights = {80, 120, 160};
  float startX = obstacleX + 60 + 15; // spikeWidth + 15
  float longBlockX = startX + 3 * (blockWidth + blockSpacing) + 30;
  float longBlockWidth = 600;
  float portalX = longBlockX + longBlockWidth + 30;
  float portalWidth = 40;

  if (playerX + playerSize > portalX && playerX < portalX + portalWidth) {
    flyingMode = true;
    flyingCounter = 0;
    flyingJustStarted = true;
    // Move player to safe Y position (middle of screen or below ceiling spikes)
    playerY = height/2;  // Adjust this to a safe spot below ceiling spikes
  }
}
