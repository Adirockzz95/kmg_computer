
import socket

HOST = "127.0.0.1"
PORT = 5000

def main():
    with socket.create_connection((HOST, PORT)) as sock:
        print("Connected to Godot")

        while True:
            key = input("Send B/C/F/E (Q to quit): ").strip().upper()

            if key == "Q":
                break

            if key in ("B", "C", "F", "E"):
                sock.sendall(key.encode("ascii"))
                print("Sent:", key)
            else:
                print("Invalid key")

if __name__ == "__main__":
    main()
