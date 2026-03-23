## Storage Systems

For the hospital network's four goals, I selected the following storage systems:

**Goal 1 — Predict Patient Readmission:** Historical treatment data is stored in a **Data Lake (AWS S3 + Delta Lake)**. This provides a schema-flexible, scalable repository of past diagnoses, lab results, and discharge summaries that can be used as training data for a machine learning model (e.g., XGBoost or a neural network). The Data Lake feeds a **ML Pipeline (Apache Spark + MLflow)** that trains and serves the readmission risk predictor.

**Goal 2 — Doctor Query Interface (Plain English):** Patient records are vectorised using a language embedding model and stored in a **Vector Database (Pinecone)**. When a doctor types a question like "Has this patient had a cardiac event before?", it is converted to a vector and matched against the patient's embedded clinical notes. This enables semantic search far beyond what keyword-based SQL can achieve.

**Goal 3 — Monthly Management Reports:** Aggregated data from the operational RDBMS is loaded nightly into a **Data Warehouse (Amazon Redshift)**. BI tools (e.g., Tableau) connect to Redshift to generate bed-occupancy and department-wise cost reports using OLAP queries.

**Goal 4 — Real-Time ICU Vitals:** A streaming pipeline uses **Apache Kafka** to ingest real-time vitals (heart rate, blood pressure, SpO2) from ICU devices. The stream feeds a **Time-Series Database (InfluxDB)**, which is optimised for high-frequency, timestamped numerical data.

The operational core — patient registrations, appointments, and prescriptions — lives in a **PostgreSQL RDBMS**, which is the authoritative transactional source of truth.

---

## OLTP vs OLAP Boundary

The **OLTP boundary** ends at the PostgreSQL RDBMS. Any write that a doctor, nurse, or admission clerk performs — creating a new patient record, updating a prescription, logging a diagnosis — happens in PostgreSQL using ACID transactions. These operations require sub-second response times and strict consistency.

The **OLAP boundary** begins when data crosses into the Data Warehouse (Redshift). An ETL/ELT pipeline runs nightly, extracting the previous day's transactions from PostgreSQL, transforming them (standardising date formats, aggregating totals), and loading them into Redshift's star schema. From that point, all analytical queries — monthly trend analysis, department cost breakdowns, bed utilisation — are executed against Redshift, never against the live PostgreSQL database. This separation ensures that heavy analytical queries never degrade the performance of the real-time clinical system.

---

## Trade-offs

**Trade-off: Operational Complexity vs. Capability**

The most significant trade-off in this architecture is its **operational complexity**. The design uses five distinct systems (PostgreSQL, Redshift, Pinecone, Kafka + InfluxDB, and a Data Lake), each requiring separate expertise to manage, monitor, and scale. For a mid-sized hospital, this could strain the IT team's capacity and increase infrastructure costs.

**Mitigation:** The hospital should adopt a managed cloud platform (AWS, Azure, or GCP) for all components, which eliminates infrastructure maintenance. Additionally, the team should implement a **unified observability layer** (e.g., Datadog or Grafana) to monitor all five systems from a single dashboard. In the medium term, the architecture could consolidate the Data Lake and Data Warehouse into a **Data Lakehouse** (using AWS Athena on S3), reducing the number of managed systems from five to four without sacrificing capability.
