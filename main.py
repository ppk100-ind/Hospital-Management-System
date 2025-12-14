import mysql.connector
import pandas as pd
from tabulate import tabulate
import pwinput
import sys
from datetime import date

# DATABASE CONNECTION

def get_db_connection():
    """Return MySQL connection object."""
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="1234",
        database="Hospital_Management",
    )

# HELPER FUNCTIONS

def print_table(df):
    if df.empty:
        print("\nNo records found.\n")
    else:
        print(tabulate(df, headers='keys', tablefmt='psql', showindex=False))
        print()

def input_nonempty(prompt):
    val = input(prompt).strip()
    while not val:
        print("Input cannot be empty!")
        val = input(prompt).strip()
    return val

def input_int(prompt):
    while True:
        val = input(prompt).strip()
        if val.isdigit():
            return int(val)
        print("Please enter a valid number.")

def generate_new_id(prefix, table_name, id_column):
    """Generates the next ID like D001, R005, etc."""
    conn = get_db_connection()
    cur = conn.cursor()
    cur.execute(f"SELECT {id_column} FROM {table_name} ORDER BY {id_column} DESC LIMIT 1")
    last = cur.fetchone()
    conn.close()

    if not last or not last[0]:
        return f"{prefix}001"
    else:
        last_num = int(last[0][1:])
        new_num = last_num + 1
        return f"{prefix}{new_num:03d}"

# LOGIN FUNCTION 

def login():
    conn = get_db_connection()
    cur = conn.cursor(dictionary=True)
    print("\n--- LOGIN ---")
    username = input_nonempty("Username: ")
    password = pwinput.pwinput("Password: ", mask='*')
    cur.execute("SELECT userID, username, role FROM users WHERE username=%s AND password=%s", (username, password))
    user = cur.fetchone()
    conn.close()

    if not user:
        print("\nInvalid username or password.\n")
        return None
    else:
        print(f"\nLogged in successfully as {user['role'].upper()} ({user['userID']})\n")
        return user

# ADDING DOCTOR DETAILS OR RECORDS

def add_doctor(admin_id):
    conn = get_db_connection()
    cur = conn.cursor()
    print("\n--- Add Doctor ---")
    doctor_id = generate_new_id('D', 'doctors', 'doctor_id')
    name = input_nonempty("Name: ")
    spec = input_nonempty("Specialization: ")
    phone = input("Phone: ")
    email = input("Email: ")
    exp = input_int("Experience (years): ")
    fees = float(input("Consultation fees: ") or 0)
    avail = input("Availability (e.g. Mon-Fri 10AM-4PM): ")

    cur.execute("""INSERT INTO doctors 
                (doctor_id, name, specialization, phone, email, experience, fees, availability)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s)""",
                (doctor_id, name, spec, phone, email, exp, fees, avail))
    conn.commit()

    uname = input_nonempty("Username for doctor: ")
    pw = pwinput.pwinput("Password: ", mask='*')
    cur.execute("""INSERT INTO users (userID, username, password, role) " \
                 VALUES (%s,%s,%s,'doctor')""", 
                 (doctor_id, uname, pw))
    conn.commit()
    print(f"\nDoctor added successfully! ID: {doctor_id}\n")
    conn.close()

# DELETING DOCTOR DETAILS OR RECORDS

def delete_doctor_record():
    conn = get_db_connection()
    cur = conn.cursor()

    print("\n--- Delete Doctor Record ---")
    doctor_id = input("Enter Doctor ID to delete: ").strip()

    confirm = input(f"Are you sure you want to delete doctor {doctor_id}? (y/n): ").lower()
    if confirm != 'y':
        print("Deletion cancelled.")
        conn.close()
        return

    cur.execute("SELECT * FROM doctors WHERE doctor_id = %s", (doctor_id,))
    if not cur.fetchone():
        print("No doctor found with this ID.")
        conn.close()
        return

    cur.execute("DELETE FROM doctors WHERE doctor_id = %s", (doctor_id,))
    cur.execute("DELETE FROM users WHERE userID = %s", (doctor_id,))

    conn.commit()
    conn.close()
    print("Doctor record deleted successfully!")

# ADDING RECEPTIONIST DETAILS

def add_receptionist(admin_id):
    conn = get_db_connection()
    cur = conn.cursor()
    print("\n--- Add Receptionist ---")
    rec_id = generate_new_id('R', 'receptionists', 'receptionist_id')
    name = input_nonempty("Name: ")
    phone = input("Phone: ")
    email = input("Email: ")
    shift = input("Shift: ")

    cur.execute("""INSERT INTO receptionists (receptionist_id, name, phone, email, shift_time)
                VALUES (%s,%s,%s,%s,%s)""", (rec_id, name, phone, email, shift))
    conn.commit()

    uname = input_nonempty("Username for receptionist: ")
    pw = pwinput.pwinput("Password: ", mask='*')
    cur.execute("INSERT INTO users (userID, username, password, role) VALUES (%s,%s,%s,'receptionist')",
                (rec_id, uname, pw))
    conn.commit()
    print(f"\nReceptionist added successfully! ID: {rec_id}\n")
    conn.close()

# DELETING RECEPTIONIST DETAILS

def delete_receptionist_record():
    conn = get_db_connection()
    cur = conn.cursor()

    print("\n--- Delete Receptionist Record ---")
    receptionist_id = input("Enter Receptionist ID to delete: ").strip()

    confirm = input(f"Are you sure you want to delete receptionist {receptionist_id}? (y/n): ").lower()
    if confirm != 'y':
        print("Deletion cancelled.")
        conn.close()
        return

    cur.execute("SELECT * FROM receptionists WHERE receptionist_id = %s", (receptionist_id,))
    if not cur.fetchone():
        print("No receptionist found with this ID.")
        conn.close()
        return

    cur.execute("DELETE FROM receptionists WHERE receptionist_id = %s", (receptionist_id,))
    cur.execute("DELETE FROM users WHERE userID = %s", (receptionist_id,))

    conn.commit()
    conn.close()
    print("Receptionist record deleted successfully!")

# VIEW DOCTORS LIST

def view_doctors():
    conn = get_db_connection()
    df = pd.read_sql("SELECT doctor_id, name, specialization, experience, fees, availability FROM doctors", conn)
    print_table(df)

# VIEW PATIENTS LIST

def view_patients():
    conn = get_db_connection()
    df = pd.read_sql("SELECT patient_id, name, age, gender, phone, email, blood_group FROM patients", conn)
    print_table(df)

# SEARCH FILTER ON DOCTOR (BY NAME)

def search_doctors_by_name():
    conn = get_db_connection()
    print("\n--- Doctor's List ---")
    view_doctors()
    
    print("1. Search Doctor by Name")
    print("2. Filter by Availability/Day")
    choice = input("Choose an option (1/2): ").strip()

    # Define base query and parameter list
    query = "SELECT doctor_id, name, specialization, experience, fees, availability FROM doctors WHERE 1=1"
    params = []

    if choice == '1':
        search = input("Enter doctor name to search (leave blank to skip): ").strip()
        if search:
            query += " AND name LIKE %s"
            params.append(f"%{search}%")

    elif choice == '2':
        avail = input("Enter availability/day to filter (leave blank to skip): ").strip()
        if avail:
            query += " AND availability LIKE %s"
            params.append(f"%{avail}%")

    # Execute and display
    df = pd.read_sql(query, conn, params=tuple(params))
    print_table(df)
    conn.close()

# VIEW RECEPTIONISTS LIST

def view_receptionists():
    conn = get_db_connection()
    df = pd.read_sql("SELECT receptionist_id, name, phone, email, shift_time FROM receptionists", conn)
    print_table(df)
    conn.close()

# VIEWING ALL APPOINTMENTS

def view_all_appointments():
    conn = get_db_connection()
    q = """SELECT a.appointment_id, p.name AS patient, d.name AS doctor, 
           a.appointment_date, a.appointment_time, a.reason
           FROM appointments a 
           JOIN patients p ON a.patient_id=p.patient_id
           JOIN doctors d ON a.doctor_id=d.doctor_id
           ORDER BY a.appointment_date, a.appointment_time"""
    df = pd.read_sql(q, conn)
    print_table(df)
    conn.close()

# ADDING PATIENTS DETAILS

def add_patient(rec_id):
    conn = get_db_connection()
    cur = conn.cursor()
    print("\n--- Add Patient ---")
    patient_id = generate_new_id('P', 'patients', 'patient_id')
    name = input_nonempty("Name: ")
    age = input_int("Age: ")
    gender = input_nonempty("Gender: ")
    phone = input("Phone: ")
    email = input("Email: ")
    blood = input("Blood Group: ")
    history = input("Medical History: ")

    cur.execute("""INSERT INTO patients 
                (patient_id, name, age, gender, phone, email, blood_group, medical_history)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s)""",
                (patient_id, name, age, gender, phone, email, blood, history))
    conn.commit()

    create_login = input("Create login for this patient? (y/n): ").lower()
    if create_login == 'y':
        uname = input_nonempty("Username: ")
        pw = pwinput.pwinput("Password: ", mask='*')
        cur.execute("INSERT INTO users (userID, username, password, role) VALUES (%s,%s,%s,'patient')",
                    (patient_id, uname, pw))
        conn.commit()

    print(f"\nPatient added successfully! ID: {patient_id}\n")
    conn.close()

# DELETING PATIENT'S DETAILS 

def delete_patient_record():
    conn = get_db_connection()
    cur = conn.cursor()

    print("\n--- Delete Patient Record ---")
    patient_id = input("Enter Patient ID to delete: ").strip()

    # Confirm before deletion
    confirm = input(f"Are you sure you want to delete patient {patient_id}? (y/n): ").lower()
    if confirm != 'y':
        print("Deletion cancelled.")
        conn.close()
        return

    cur.execute("SELECT * FROM patients WHERE patient_id = %s", (patient_id,))
    if not cur.fetchone():
        print("No patient found with this ID.")
        conn.close()
        return

    cur.execute("DELETE FROM patients WHERE patient_id = %s", (patient_id,))
    cur.execute("DELETE FROM users WHERE userID = %s", (patient_id,))

    conn.commit()
    conn.close()
    print("Patient record deleted successfully!")

# CREATING APPOINTMENTS

def create_appointment(rec_id):
    conn = get_db_connection()
    cur = conn.cursor()
    print("\n--- Create Appointment ---")
    pid = input_nonempty("Patient ID : ")
    did = input_nonempty("Doctor ID : ")
    date_ = input_nonempty("Date (YYYY-MM-DD): ")
    time_ = input_nonempty("Time (HH:MM): ")
    reason = input("Reason: ")
    cur.execute("""INSERT INTO appointments (patient_id, doctor_id, appointment_date, appointment_time, reason, created_by)
                VALUES (%s,%s,%s,%s,%s,%s)""",
                (pid, did, date_, time_, reason, rec_id))
    conn.commit()
    print("\nAppointment created successfully!\n")
    conn.close()

# MANAGING TEST (VIEWING ALL TESTS, ADDING NEW TESTS, UPDATING ANY INFORMATION, DELETING TESTS)

def manage_tests(rec_id):
    while True:
        print("\n--- Manage Tests ---")
        print("1. View Tests")
        print("2. Add Test")
        print("3. Update Test")
        print("4. Delete Test")
        print("5. Back")
        ch = input("Choice: ")
        if ch == '1': view_tests()
        elif ch == '2': add_test(rec_id)
        elif ch == '3': update_test(rec_id)
        elif ch == '4': delete_test()
        elif ch == '5': break
        else: print("Invalid choice!")

# VIEWING TEST LIST

def view_tests():
    conn = get_db_connection()
    df = pd.read_sql("SELECT test_id, test_name, price, description FROM tests", conn)
    print_table(df)
    conn.close()

# ADDING TESTS

def add_test(rec_id):
    conn = get_db_connection()
    cur = conn.cursor()
    name = input_nonempty("Test Name: ")
    price = float(input("Price: ") or 0)
    desc = input("Description: ")
    cur.execute("INSERT INTO tests (test_name, price, description, last_updated_by) VALUES (%s,%s,%s,%s)",
                (name, price, desc, rec_id))
    conn.commit()
    print("\nTest added successfully!\n")
    conn.close()

# UPDATING TESTS INFO

def update_test(rec_id):
    conn = get_db_connection()
    cur = conn.cursor()
    tid = input_int("Enter Test ID: ")
    new_price = input("New Price (blank to skip): ").strip()
    new_desc = input("New Description (blank to skip): ").strip()
    if new_price:
        cur.execute("UPDATE tests SET price=%s, last_updated_by=%s WHERE test_id=%s",
                    (float(new_price), rec_id, tid))
    if new_desc:
        cur.execute("UPDATE tests SET description=%s, last_updated_by=%s WHERE test_id=%s",
                    (new_desc, rec_id, tid))
    conn.commit()
    print("\nTest updated!\n")
    conn.close()

# DELETING TESTS

def delete_test():
    conn = get_db_connection()
    cur = conn.cursor()
    tid = input_int("Enter Test ID to delete: ")
    cur.execute("DELETE FROM tests WHERE test_id=%s", (tid,))
    conn.commit()
    print("\nTest deleted!\n")
    conn.close()

# SEARCH FILTER ON PATIENT ( BY NAME )

def search_patient_by_name():
    conn = get_db_connection()
    print("\n--- Patient's List ---")
    view_patients()
    name = input("Enter patient name to search: ").strip()
    query = "SELECT patient_id, name, age, gender, phone, email, blood_group FROM patients WHERE name LIKE %s"
    df = pd.read_sql(query, conn, params=(f"%{name}%",))
    print_table(df)
    conn.close()

# VIEWING TODAYS APPOINTMENTS

def view_todays_appointments(doc_id):
    conn = get_db_connection()
    today = date.today().isoformat()
    q = """SELECT a.appointment_id, p.name AS patient, a.appointment_time, a.reason
           FROM appointments a JOIN patients p ON a.patient_id=p.patient_id
           WHERE a.doctor_id=%s AND a.appointment_date=%s
           ORDER BY a.appointment_time"""
    df = pd.read_sql(q, conn, params=(doc_id, today))
    print_table(df)
    print("1. View patient details")
    print("2. Back")
    ch = input("Choice: ")
    if ch == '1':
        name = input("Enter patient name to search: ").strip()
        query = "SELECT * FROM patients WHERE name LIKE %s"
        df = pd.read_sql(query, conn, params=(f"%{name}%",))
        print_table(df)
    else: 
        print("Returning to menu...")
    conn.close()

# UPLOADING REPORTS

def upload_report(doc_id):
    conn = get_db_connection()
    cur = conn.cursor()
    print("\n--- Upload Report ---")
    pid = input_nonempty("Patient ID: ")
    diag = input("Diagnosis: ")
    tests = input("Recommended Tests: ")
    rec = input("Recommendations: ")
    cur.execute("""INSERT INTO reports (patient_id, doctor_id, diagnosis, prescribed_tests, recommendations)
                VALUES (%s,%s,%s,%s,%s)""",
                (pid, doc_id, diag, tests, rec))
    conn.commit()
    print("\nReport uploaded successfully!\n")
    conn.close()

# DOCTOR VIEWING THEIR REPORTS (THAT THEY EXAMINED)

def view_my_reports_doctor(doc_id):
    conn = get_db_connection()
    query = """
        SELECT r.report_id, p.name AS patient, r.diagnosis, r.prescribed_tests, r.recommendations, r.report_date
        FROM reports r
        JOIN patients p ON r.patient_id = p.patient_id
        WHERE r.doctor_id = %s
    """
    df = pd.read_sql(query, conn, params=(doc_id,))
    print_table(df)
    conn.close()


# PATIENT VIEWING THE APPOINTMENTS

def view_my_appointments(pid):
    conn = get_db_connection()
    q = """SELECT a.appointment_id, d.name AS doctor, a.appointment_date, a.appointment_time, a.reason
           FROM appointments a JOIN doctors d ON a.doctor_id=d.doctor_id
           WHERE a.patient_id=%s ORDER BY a.appointment_date DESC"""
    df = pd.read_sql(q, conn, params=(pid,))
    print_table(df)
    conn.close()

# PATIENT VIEWING IT'S OWN REPORT 

def view_my_reports_patient(pid):
    conn = get_db_connection()
    q = """SELECT r.report_id, d.name AS doctor, r.diagnosis, r.prescribed_tests, r.recommendations, r.report_date
           FROM reports r JOIN doctors d ON r.doctor_id=d.doctor_id
           WHERE r.patient_id=%s ORDER BY r.report_date DESC"""
    df = pd.read_sql(q, conn, params=(pid,))
    print_table(df)
    conn.close()

# PATIENT SEEING THEIR INFO

def view_my_info(pid):
    conn = get_db_connection()
    q = "SELECT name, age, gender, phone, email, blood_group, medical_history FROM patients WHERE patient_id=%s"
    df = pd.read_sql(q, conn, params=(pid,))
    print_table(df)
    conn.close()

# PATIENT CAN UPDATE THEIR INFO

def update_patient_info(user_id):
    conn = get_db_connection()
    cur = conn.cursor()

    print("\n--- Update Patient Information ---")
    # Fetch current details
    cur.execute("SELECT * FROM patients WHERE patient_id = %s", (user_id,))
    patient = cur.fetchone()

    if not patient:
        print("No patient found with this ID.")
        conn.close()
        return

    # Display current info
    print("\nCurrent Details:")
    print(f"Name: {patient[1]}")
    print(f"Age: {patient[2]}")
    print(f"Gender: {patient[3]}")
    print(f"Phone: {patient[4]}")
    print(f"Email: {patient[5]}")
    print(f"Blood Group: {patient[6]}")
    print(f"Medical History: {patient[7]}")

    # Ask what user wants to update
    print("\nLeave blank to keep existing value.")
    name = input("New Name: ").strip() or patient[1]
    age = input("New Age: ").strip() or patient[2]
    gender = input("New Gender: ").strip() or patient[3]
    phone = input("New Phone: ").strip() or patient[4]
    email = input("New Email: ").strip() or patient[5]
    blood = input("New Blood Group: ").strip() or patient[6]
    history = input("New Medical History: ").strip() or patient[7]

    cur.execute("""
        UPDATE patients
        SET name=%s, age=%s, gender=%s, phone=%s, email=%s, blood_group=%s, medical_history=%s
        WHERE patient_id=%s
    """, (name, age, gender, phone, email, blood, history, user_id))

    conn.commit()
    conn.close()
    print("\nPatient information updated successfully!")

# ADMIN MENU

def admin_menu(userID):
    while True:
        print("\n--- ADMIN MENU ---")
        print("1. Add Doctor")
        print("2. Add Receptionist")
        print("3. View Doctor's List")
        print("4. View Receptionists")
        print("5. View All Appointments")
        print("6. Delete Doctor Record")
        print("7. Delete Receptionist Record")
        print("8. Logout")
        ch = input("Choice: ")
        if ch == '1': add_doctor(userID)
        elif ch == '2': add_receptionist(userID)
        elif ch == '3': search_doctors_by_name()
        elif ch == '4': view_receptionists()
        elif ch == '5': view_all_appointments()
        elif ch == '6': delete_doctor_record()
        elif ch == '7': delete_receptionist_record()
        elif ch == '8': break
        else: print("Invalid choice!")

# RECEPTIONISTS MENU

def receptionist_menu(userID):
    while True:
        print("\n--- RECEPTIONIST MENU ---")
        print("1. Add Patient")
        print("2. Create Appointment")
        print("3. Search Doctor")
        print("4. Search Patient ")
        print("5. Manage Tests")
        print("6. Delete Patient Record")
        print("7. Logout")
        ch = input("Choice: ")
        if ch == '1': add_patient(userID)
        elif ch == '2': create_appointment(userID)
        elif ch == '3': search_doctors_by_name()
        elif ch == '4': search_patient_by_name()
        elif ch == '5': manage_tests(userID)
        elif ch == '6': delete_patient_record()
        elif ch == '7': break
        else: print("Invalid choice!")

# DOCTOR'S MENU

def doctor_menu(userID):
    while True:
        print("\n--- DOCTOR MENU ---")
        print("1. View Today's Appointments")
        print("2. Upload Report")
        print("3. View My Reports")
        print("4. Logout")
        ch = input("Choice: ")
        if ch == '1': view_todays_appointments(userID)
        elif ch == '2': upload_report(userID)
        elif ch == '3': view_my_reports_doctor(userID)
        elif ch == '4': break
        else: print("Invalid choice!")

# PATIENT'S MENU

def patient_menu(userID):
    while True:
        print("\n--- PATIENT MENU ---")
        print("1. View My Appointments")
        print("2. View My Reports")
        print("3. View Doctors (Search/Availability Filter)")
        print("4. View My Info")
        print("5. Update My Information")
        print("6. View Tests list")
        print("7. Logout")
        ch = input("Choice: ")
        if ch == '1': view_my_appointments(userID)
        elif ch == '2': view_my_reports_patient(userID)
        elif ch == '3': search_doctors_by_name()
        elif ch == '4': view_my_info(userID)
        elif ch == '5': update_patient_info(userID)
        elif ch == '6': view_tests()
        elif ch == '7': break
        else: print("Invalid choice!")

# MAIN MENU

def main():
    print("--- HOSPITAL MANAGEMENT SYSTEM ---")
    while True:
        print("\nMain Menu:")
        print("1. Admin Login")
        print("2. Receptionist Login")
        print("3. Doctor Login")
        print("4. Patient Login")
        print("5. Exit")
        ch = input("Choice: ")
        if ch == '5':
            print("Thank You!!!")
            sys.exit()
        user = login()
        if not user:
            continue
        role = user['role']
        if role == 'admin': admin_menu(user['userID'])
        elif role == 'receptionist': receptionist_menu(user['userID'])
        elif role == 'doctor': doctor_menu(user['userID'])
        elif role == 'patient': patient_menu(user['userID'])
        else: print("Invalid role!")

if __name__ == "__main__":
    main()