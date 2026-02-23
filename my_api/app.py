from flask import Flask, request, jsonify
import json
import os

app = Flask(__name__)

DATA_FILE = "users.json"

def load_users():
    if not os.path.exists(DATA_FILE):
        return []
    with open(DATA_FILE, "r") as f:
        return json.load(f)


def save_users(users):
    with open(DATA_FILE, "w") as f:
        json.dump(users, f, indent=4)

@app.route("/users", methods=["GET"])
def get_users():
    return jsonify(load_users())


@app.route("/users/<int:user_id>", methods=["GET"])
def get_user(user_id):
    users = load_users()
    user = next((u for u in users if u["id"] == user_id), None)

    if user:
        return jsonify(user)
    return jsonify({"error": "User not found"}), 404

@app.route("/users", methods=["POST"])
def create_user():
    users = load_users()
    data = request.json

    new_id = max([u["id"] for u in users], default=0) + 1

    new_user = {
        "id": new_id,
        "name": data.get("name", ""),
        "email": data.get("email", ""),
        "phone": data.get("phone", ""),
        "address": {
            "street": data.get("address", {}).get("street", ""),
            "city": data.get("address", {}).get("city", ""),
            "zipcode": data.get("address", {}).get("zipcode", ""),
            "geo": {
                "lat": data.get("address", {}).get("geo", {}).get("lat", ""),
                "lng": data.get("address", {}).get("geo", {}).get("lng", "")
            }
        },
        "company": {
            "name": data.get("company", {}).get("name", "")
        }
    }

    users.append(new_user)
    save_users(users)

    return jsonify(new_user), 201

@app.route("/users/<int:user_id>", methods=["PUT"])
def update_user(user_id):
    users = load_users()
    data = request.json

    for user in users:
        if user["id"] == user_id:
            user["name"] = data.get("name", user["name"])
            user["email"] = data.get("email", user["email"])
            user["phone"] = data.get("phone", user["phone"])

            if "address" in data:
                addr = data["address"]
                user["address"]["street"] = addr.get("street", user["address"]["street"])
                user["address"]["city"] = addr.get("city", user["address"]["city"])
                user["address"]["zipcode"] = addr.get("zipcode", user["address"]["zipcode"])
                if "geo" in addr:
                    user["address"]["geo"]["lat"] = addr["geo"].get("lat", user["address"]["geo"]["lat"])
                    user["address"]["geo"]["lng"] = addr["geo"].get("lng", user["address"]["geo"]["lng"])

            if "company" in data:
                comp = data["company"]
                user["company"]["name"] = comp.get("name", user["company"]["name"])

            save_users(users)
            return jsonify(user)

    return jsonify({"error": "User not found"}), 404

@app.route("/users/<int:user_id>", methods=["DELETE"])
def delete_user(user_id):
    users = load_users()
    new_users = [u for u in users if u["id"] != user_id]

    if len(new_users) == len(users):
        return jsonify({"error": "User not found"}), 404

    save_users(new_users)
    return jsonify({"message": "User deleted"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)