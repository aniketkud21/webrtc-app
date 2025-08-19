defmodule WebRtcBasics.RoomsStore do

  @moduledoc """
  A GenServer to manage rooms and participants in a WebRTC application.
  It allows creating rooms, adding participants, removing participants,
  retrieving participants, and checking if a room is full.

  Room State Structure:
  %{
    "room_id_1" => ["participant_id_1", "participant_id_2"],
    "room_id_2" => ["participant_id_3"]
  }
  """
  use GenServer

  def start_link(_args) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def create_room(room_id) do
    GenServer.call(__MODULE__, {:create_room, room_id})
  end

  def add_participant(room_id, participant_id) do
    GenServer.call(__MODULE__, {:add_participant, room_id, participant_id})
  end

  def remove_participant(room_id, participant_id) do
    GenServer.call(__MODULE__, {:remove_participant, room_id, participant_id})
  end

  def get_participants(room_id) do
    GenServer.call(__MODULE__, {:get_participants, room_id})
  end

  def delete_room(room_id) do
    GenServer.cast(__MODULE__, {:delete_room, room_id})
  end

  def is_room_full?(room_id) do
    GenServer.call(__MODULE__, {:is_room_full, room_id})
  end

  @impl true
  def init(rooms_state) do
    {:ok, rooms_state}
  end

  @impl true
  def handle_call({:create_room, room_id}, _from, state) do
    if Map.has_key?(state, room_id) do
      {:reply, {:ok, "room_already_exists"}, state}
    else
      new_room_state = Map.put(state, room_id, [])
      {:reply, {:ok, "new_room_created"}, new_room_state}
    end
  end

  @impl true
  def handle_call({:add_participant, room_id, participant_id}, _from, state) do
    if Map.has_key?(state, room_id) do
      participant_list = Map.get(state, room_id)

      if length(participant_list) == 2 do
        # If the room already has 2 participants, return an error
        {:reply, {:error, :room_full}, state}
      else
        # Add the participant to the room
        updated_participant_list = participant_list ++ [participant_id]
        updated_room_state = Map.put(state, room_id, updated_participant_list)
        {:reply, :ok, updated_room_state}
      end
    else
      {:reply, {:error, :room_not_found}, state}
    end
  end

  @impl true
  def handle_call({:remove_participant, room_id, participant_id}, _from, state) do
    if Map.has_key?(state, room_id) do
      participant_list = Map.get(state, room_id)

      if participant_id in participant_list do
        updated_list = Enum.filter(participant_list, fn id -> id != participant_id end)
        new_state = Map.put(state, room_id, updated_list)
        {:reply, :ok, new_state}
      else
        {:reply, {:error, :participant_not_found}, state}
      end
    else
      {:reply, {:error, :room_not_found}, state}
    end
  end

  def handle_call({:get_participants, room_id}, _from, state) do
    if Map.has_key?(state, room_id) do
      participant_list = Map.get(state, room_id)

      {:reply, {:ok, participant_list}, state}
    else
      {:reply, {:error, :room_not_found}, state}
    end
  end

  @impl true
  def handle_cast({:delete_room, room_id}, state) do
    new_state = Map.delete(state, room_id)
    {:noreply, new_state}
  end

  # Reuse this in add participant
  @impl true
  def handle_call({:is_room_full, room_id}, _from, state) do
    if Map.has_key?(state, room_id) do
      participant_list = Map.get(state, room_id)
      is_full = length(participant_list) == 2
      {:reply, is_full, state}
    else
      {:reply, {:error, :room_not_found}, state}
    end
  end
end
