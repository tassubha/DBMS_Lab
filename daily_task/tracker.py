from flask import Flask, render_template, request, redirect, url_for
from pymongo import MongoClient
from bson.objectid import ObjectId
from datetime import datetime

app = Flask(__name__)

# MongoDB connection
client = MongoClient("mongodb://localhost:27017/")

# Database and collection
db = client["daily_task_tracker_db"]
tasks_collection = db["tasks"]


@app.route("/")
def home():
    # Get today's date
    today_date = datetime.now().strftime("%Y-%m-%d")

    # Show only today's tasks
    tasks = list(
        tasks_collection.find({"date": today_date}).sort("start_time", 1)
    )

    return render_template("index.html", tasks=tasks, today_date=today_date)


@app.route("/add", methods=["POST"])
def add_task():
    task_name = request.form.get("task")
    start_time = request.form.get("start_time")
    end_time = request.form.get("end_time")

    today_date = datetime.now().strftime("%Y-%m-%d")

    if task_name and start_time and end_time:
        task_data = {
            "task": task_name,
            "start_time": start_time,
            "end_time": end_time,
            "date": today_date,
            "created_at": datetime.now()
        }

        tasks_collection.insert_one(task_data)

    return redirect(url_for("home"))


@app.route("/complete/<task_id>", methods=["POST"])
def complete_task(task_id):
    # Delete task from MongoDB after checkbox is checked
    tasks_collection.delete_one({"_id": ObjectId(task_id)})

    return redirect(url_for("home"))


@app.route("/delete_all", methods=["POST"])
def delete_all_tasks():
    today_date = datetime.now().strftime("%Y-%m-%d")

    # Delete only today's tasks
    tasks_collection.delete_many({"date": today_date})

    return redirect(url_for("home"))


if __name__ == "__main__":
    app.run(debug=True)