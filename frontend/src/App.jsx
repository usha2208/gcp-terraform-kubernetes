
import { useState, useEffect } from "react";
import "./App.css";

// FastAPI backend address
const API_URL = "/api";

function App() {
  const [incidents, setIncidents] = useState([]);
  const [title, setTitle] = useState("");
  const [severity, setSeverity] = useState("Low");
  const [error, setError] = useState("");

  // GET: Load incidents from FastAPI
  const fetchIncidents = async () => {
    try {
      const response = await fetch(`${API_URL}/incidents`);

      if (!response.ok) {
        throw new Error("Failed to fetch incidents");
      }

      const data = await response.json();
      setIncidents(data);
      setError("");
    } catch (err) {
      console.error(err);
      setError("Unable to load incidents from FastAPI");
    }
  };

  // Fetch incidents when dashboard opens
  useEffect(() => {
    fetchIncidents();
  }, []);

  // POST: Create incident in FastAPI
  const addIncident = async () => {
    if (!title.trim()) return;

    try {
      const response = await fetch(`${API_URL}/incidents`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          title: title.trim(),
          severity: severity,
        }),
      });

      if (!response.ok) {
        throw new Error("Failed to create incident");
      }

      setTitle("");
      await fetchIncidents();
    } catch (err) {
      console.error(err);
      setError("Unable to create incident");
    }
  };

  // PATCH: Update incident status in FastAPI
  const updateStatus = async (id, status) => {
    try {
      const response = await fetch(`${API_URL}/incidents/${id}`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
        },
        body: JSON.stringify({ status }),
      });

      if (!response.ok) {
        throw new Error("Failed to update incident");
      }

      await fetchIncidents();
    } catch (err) {
      console.error(err);
      setError("Unable to update incident status");
    }
  };

  const openCount = incidents.filter(
    (incident) => incident.status === "Open"
  ).length;

  const resolvedCount = incidents.filter(
    (incident) => incident.status === "Resolved"
  ).length;

  return (
    <div className="dashboard">
      <h1>CloudOps Incident Management</h1>
      <p>Monitor and manage cloud infrastructure incidents</p>

      {error && <p style={{ color: "red" }}>{error}</p>}

      <div className="stats">
        <div className="stat-card">
          <h3>Total Incidents</h3>
          <h2>{incidents.length}</h2>
        </div>
        <div className="stat-card">
          <h3>Open Incidents</h3>
          <h2>{openCount}</h2>
        </div>
        <div className="stat-card">
          <h3>Resolved Incidents</h3>
          <h2>{resolvedCount}</h2>
        </div>
      </div>

      <h2>Create Incident</h2>
      <div className="form">
        <input
          type="text"
          placeholder="Enter incident title"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
        />

        <select
          value={severity}
          onChange={(e) => setSeverity(e.target.value)}
        >
          <option>Low</option>
          <option>Medium</option>
          <option>High</option>
          <option>Critical</option>
        </select>

        <button onClick={addIncident}>Create Incident</button>
      </div>

      <h2>Incident List</h2>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>Incident</th>
            <th>Severity</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          {incidents.map((incident) => (
            <tr key={incident.id}>
              <td>{incident.id}</td>
              <td>{incident.title}</td>
              <td>{incident.severity}</td>
              <td>
                <select
                  value={incident.status}
                  onChange={(e) =>
                    updateStatus(incident.id, e.target.value)
                  }
                >
                  <option>Open</option>
                  <option>Investigating</option>
                  <option>Resolved</option>
                </select>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default App;
