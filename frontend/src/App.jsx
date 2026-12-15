
import { useState } from "react";
import "./App.css";

function App() {
  const [incidents, setIncidents] = useState([
    {
      id: 1,
      title: "Cloud Run 502 Error",
      severity: "Critical",
      status: "Open",
    },
    {
      id: 2,
      title: "Cloud SQL Connection Timeout",
      severity: "High",
      status: "Investigating",
    },
    {
      id: 3,
      title: "Terraform Deployment Failure",
      severity: "Medium",
      status: "Resolved",
    },
  ]);

  const [title, setTitle] = useState("");
  const [severity, setSeverity] = useState("Low");

  const addIncident = () => {
    if (!title.trim()) return;

    const newIncident = {
      id: Date.now(),
      title: title.trim(),
      severity: severity,
      status: "Open",
    };

    setIncidents([...incidents, newIncident]);
    setTitle("");
  };

  const updateStatus = (id, status) => {
    setIncidents(
      incidents.map((incident) =>
        incident.id === id ? { ...incident, status } : incident
      )
    );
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
