// NOTE: The contents of this file will only be executed if
// you uncomment its entry in "assets/js/app.js".

// Bring in Phoenix channels client library:
import { Socket } from "phoenix";
import { v4 as uuidv4 } from "uuid";

const joinButton = document.getElementById("join");
const roomInput = document.getElementById("roomName");
const lobby = document.getElementById("video-chat-lobby");
const room = document.getElementById("video-chat-room");
let userVideo = document.getElementById("user-video");
let peerVideo = document.getElementById("peer-video");

// Free STUN servers available from google
const servers = {
  iceServers: [
    {
      urls: ["stun:stun1.l.google.com:19302"],
    },
  ],
  iceCandidatePoolSize: 10,
};

// Global State

// Establish the RTCPeerConnection
// rtcPeerConnection = new RTCPeerConnection(servers);
let rtcPeerConnection = null;
let localStream = null;
remoteStream = new MediaStream();

let channel = null;

let userID = uuidv4();
console.log("Your UUID is: " + userID);

// And connect to the path in "lib/web_rtc_basics_web/endpoint.ex". We pass the
// token for authentication. Read below how it should be used.

let socket = new Socket("/room_socket", { params: { userID: userID } });

joinButton.addEventListener("click", function () {
  if (roomInput.value.trim() === "") {
    alert("Please enter a room name");
  } else {
    const roomName = roomInput.value.trim();
    console.log("Joining room:", roomName);

    socket.connect();

    channel = socket.channel("room:" + roomName, {});
    channel
      .join()
      .receive("ok", async (resp) => {
        console.log("Joined successfully", resp);

        toggleViewToRoom();

        localStream = await fetchAudioVideo();
        setLocalAudioVideo(localStream);

        await triggerCallConnection(resp.is_room_full);
        console.log("func terminated");
      })
      .receive("error", (resp) => {
        console.log("Unable to join", resp);
        alert("Failed to join the room.");
        socket.disconnect(); // Disconnect if join fails
      });

    channel.on("candidate", async (payload) => {
      if (payload.userID != userID) {
        console.log("Received ICE candidate:", payload.candidate);
        if (payload.candidate) {
          // Initialize the RTCPeerConnection
          // rtcPeerConnection = new RTCPeerConnection(servers);

          iceCandidate = new RTCIceCandidate(payload.candidate);
          await rtcPeerConnection.addIceCandidate(iceCandidate);
        }
      }
    });

    channel.on("offer", async (payload) => {
      console.log(payload.userID)
      console.log(userID)
      if (payload.userID != userID) {
        console.log("Received offer:", payload);
        if (payload.offer) {
          // Initialize the RTCPeerConnection
          rtcPeerConnection = new RTCPeerConnection(servers);

          // Set up an event listener to pull tracks from the remote peer stream when they are available
          rtcPeerConnection.ontrack = (event) => {
            event.streams[0].getTracks().forEach((track) => {
              console.log("Adding remote track:", track);
              remoteStream.addTrack(track);
              peerVideo.srcObject = remoteStream;
            });
          };

          // Listener for receiving Ice Candidates
          rtcPeerConnection.onicecandidate = function (event) {
            if (event.candidate) {
              console.log("New ICE candidate:", event.candidate);
              // Send the candidate to the other peer
              channel.push("candidate", {
                candidate: event.candidate,
                userID: userID,
              });
            } else {
              console.log("All ICE candidates have been sent.");
            }
          };

          // Add Tracks to the RTCPeerConnection
          addTracks(localStream);

          offer = new RTCSessionDescription(payload.offer);
          await rtcPeerConnection.setRemoteDescription(offer);

          answer = await rtcPeerConnection.createAnswer();
          await rtcPeerConnection.setLocalDescription(answer);
          channel.push("answer", { answer: answer, userID: userID });
        }
      }
    });

    channel.on("answer", async (payload) => {
      if (payload.userID != userID) {
        console.log("Received answer:", payload);
        if (payload.answer) {
          console.log(rtcPeerConnection);
          answer = new RTCSessionDescription(payload.answer);
          await rtcPeerConnection.setRemoteDescription(answer);
        }
      }
    });
  }
});

async function triggerCallConnection(isRoomFull) {
  if (isRoomFull) {
    // Initialize the RTCPeerConnection
    rtcPeerConnection = new RTCPeerConnection(servers);

    // Listener for receiving Ice Candidates
    rtcPeerConnection.onicecandidate = function (event) {
      if (event.candidate) {
        console.log("New ICE candidate:", event.candidate);
        // Send the candidate to the other peer
        channel.push("candidate", {
          candidate: event.candidate,
          userID: userID,
        });
      } else {
        console.log("All ICE candidates have been sent.");
      }
    };

    // Set up an event listener to pull tracks from the remote peer stream when they are available
    rtcPeerConnection.ontrack = (event) => {
      event.streams[0].getTracks().forEach((track) => {
        remoteStream.addTrack(track);
        peerVideo.srcObject = remoteStream;
      });
    };

    // Add Tracks to the RTCPeerConnection
    addTracks(localStream);

    // Set Offer in LocalDescription
    offer = await rtcPeerConnection.createOffer();
    rtcPeerConnection.setLocalDescription(offer);

    console.log(rtcPeerConnection);

    // Send the offer to the other peer
    channel.push("offer", { offer: offer, userID: userID });
  }
}

async function fetchAudioVideo() {
  constraints = { audio: true, video: { width: 1280, height: 720 } };
  localStream = await navigator.mediaDevices.getUserMedia(constraints);
  return localStream;
}

function setLocalAudioVideo(stream) {
  // Set the local stream to the user video element
  userVideo.srcObject = stream;
  userVideo.onloadedmetadata = function (e) {
    userVideo.play();
  };
}

function addTracks(stream) {
  // Add the local stream tracks to the RTCPeerConnection
  stream.getTracks().forEach((track) => {
    console.log("Adding track to RTCPeerConnection:", track);
    rtcPeerConnection.addTrack(track, stream);
  });
}

function toggleViewToRoom() {
  lobby.classList.add("hidden");
  room.classList.remove("hidden");
}

export default socket;
