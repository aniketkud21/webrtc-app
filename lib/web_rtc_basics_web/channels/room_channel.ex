defmodule WebRtcBasicsWeb.RoomChannel do
  use WebRtcBasicsWeb, :channel

  alias WebRtcBasics.RoomsStore

  @impl true
  def join("room:lobby", _payload, socket) do
    {:ok, socket}
  end

  def join("room:" <> room_name, _payload, socket) do
    with {:room_check, {:ok, _}} <- {:room_check, RoomsStore.create_room(room_name)},
         {:add_participant, :ok} <-
           {:add_participant, RoomsStore.add_participant(room_name, socket.assigns[:user_id])} do
      socket = assign(socket, :room_name, room_name)

      is_room_full? = RoomsStore.is_room_full?(room_name)

      {:ok, %{"is_room_full" => is_room_full?}, socket}
    else
      {:add_participant, {:error, :room_full}} ->
        {:error, %{reason: "Room is full"}}

      {:add_participant, {:error, :room_not_found}} ->
        {:error, %{reason: "Room not found"}}
    end
  end

  # intercept ["offer", "answer", "candidate"]

  @impl true
  def handle_in("candidate", payload, socket) do
    IO.inspect(payload, label: "Received ICE candidate")
    broadcast(socket, "candidate", payload)

    # user_id = socket.assigns[:user_id]
    # room_name = socket.assigns[:room_name]

    # {:ok, participants_list} =  RoomsStore.get_participants(room_name)

    # participants_list
    # |> Enum.filter(fn participant_id -> participant_id != user_id end)
    # |> Enum.each(fn peer_user_id ->
    #   WebRtcBasicsWeb.Endpoint.broadcast("user:#{peer_user_id}", "candidate", payload)
    # end)



    {:noreply, socket}
  end

  def handle_in("offer", payload, socket) do
    IO.inspect(payload, label: "Received offer")

    # user_id = socket.assigns[:user_id]
    # room_name = socket.assigns[:room_name]

    # {:ok, participants_list} =  RoomsStore.get_participants(room_name)

    # participants_list
    # |> Enum.filter(fn participant_id -> participant_id != user_id end)
    # |> Enum.each(fn peer_user_id ->
    #   IO.inspect(user_id, label: "User ID")
    #   IO.inspect(peer_user_id, label: "Peer user ID")
    #   WebRtcBasicsWeb.Endpoint.broadcast("user:#{peer_user_id}", "offer", payload)
    # end)

    broadcast(socket, "offer", payload)

    {:noreply, socket}
  end

  def handle_in("answer", payload, socket) do
    IO.inspect(payload, label: "Received answer")

    broadcast(socket, "answer", payload)

    # user_id = socket.assigns[:user_id]
    # room_name = socket.assigns[:room_name]


    # {:ok, participants_list} =  RoomsStore.get_participants(room_name)

    # participants_list
    # |> Enum.filter(fn participant_id -> participant_id != user_id end)
    # |> Enum.each(fn peer_user_id ->
    #   WebRtcBasicsWeb.Endpoint.broadcast("user:#{peer_user_id}", "answer", payload)
    # end)

    {:noreply, socket}
  end

  # @impl true
  # def handle_out("offer", payload, socket) do

  #   IO.inspect(payload, label: "Interecpted offer")
  #   {:noreply, socket}
  # end

  # def handle_out("answer", payload, socket) do
  #   {:noreply, socket}
  # end

  # def handle_out("candidate", payload, socket) do
  #   {:noreply, socket}
  # end
end
