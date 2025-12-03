import SwiftUI

// MARK: - MODEL
struct Meal: Identifiable {
    let id = UUID()
    let name: String
    let calories: Int
    let date = Date()
}

// MARK: - CONTENT VIEW (SHARED UI)
struct ContentView: View {

    @State private var meals: [Meal] = []
    @State private var mealName: String = ""
    @State private var calorieInput: String = ""
    @State private var heightInput: String = "" // in feet
    @State private var weightInput: String = "" // in kilograms

    var totalCalories: Int {
        meals.reduce(0) { $0 + $1.calories }
    }

    var bmi: Double? {
        // Expect weight in kilograms and height in feet
        let heightNormalized = heightInput.replacingOccurrences(of: ",", with: ".")
        let weightNormalized = weightInput.replacingOccurrences(of: ",", with: ".")
        guard let rawHeightFeet = Double(heightNormalized), let weightKg = Double(weightNormalized) else { return nil }
        let heightMeters = rawHeightFeet * 0.3048 // feet -> meters
        guard heightMeters > 0 else { return nil }
        let value = weightKg / (heightMeters * heightMeters)
        return value.isFinite ? value : nil
    }

    var bmiCategory: String? {
        guard let v = bmi else { return nil }
        switch v {
        case ..<18.5: return "Underweight"
        case 18.5..<25: return "Normal"
        case 25..<30: return "Overweight"
        default: return "Obese"
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                VStack {
                    // CALORIES COUNTER HEADER (funky gradient card)
                    ZStack {
                        LinearGradient(colors: [.pink.opacity(0.9), .orange.opacity(0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            .ignoresSafeArea(edges: .top)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 8) {
                                Text("🔥")
                                Text("Calories today")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Text("\(totalCalories)")
                                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.white)
                                    .contentTransition(.numericText())
                                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: totalCalories)
                                Text("kcal")
                                    .font(.title3).bold()
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                                Text("\(meals.count) 🍽️")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(.white.opacity(0.2), in: Capsule())
                                    .animation(.easeInOut(duration: 0.2), value: meals.count)
                            }
                            Divider()
                                .background(.white.opacity(0.3))
                            HStack(spacing: 10) {
                                Text("🧮 BMI")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.9))
                                Text("(kg, ft)")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.8))
                                if let bmi = bmi {
                                    Text(String(format: "%.1f", bmi))
                                        .font(.headline).bold()
                                        .foregroundStyle(.white)
                                        .contentTransition(.numericText())
                                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: bmi)
                                    if let cat = bmiCategory {
                                        Text(cat)
                                            .font(.footnote)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(.white.opacity(0.2), in: Capsule())
                                            .foregroundStyle(.white)
                                    }
                                } else {
                                    Text("—")
                                        .font(.headline)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                Spacer()
                            }
                        }
                        .padding(16)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 120)
                    .padding(.bottom, 8)

                    // INPUT SECTION
                    inputSection
                        .padding(.bottom, 8)

                    // LIST SECTION
                    List {
                        // Attach onDelete to the ForEach explicitly
                        ForEach(meals) { meal in
                            HStack(spacing: 12) {
                                Text("🍽️")
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(meal.name)
                                        .font(.headline)
                                    Text(meal.date, style: .time)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("\(meal.calories) kcal")
                                    .font(.subheadline)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.orange.opacity(0.15), in: Capsule())
                            }
                            .padding(.vertical, 6)
                        }
                        .onDelete(perform: deleteMeal)
                    }
                    #if os(iOS)
                    .listStyle(.insetGrouped)
                    #else
                    .listStyle(.inset)
                    #endif
                    .padding(.bottom, 60)

                    Spacer()
                }

                // Floating Add button (duplicates Add action for convenience)
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: addMeal) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                Text("Add")
                            }
                            .font(.headline)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing), in: Capsule())
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 6)
                        }
                        .disabled(mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || calorieInput.isEmpty)
                        .padding()
                    }
                }
            }
            .navigationTitle("Calorie Tracker")
            .padding()
            // Optional: better default size on macOS
            #if os(macOS)
            .frame(minWidth: 520, minHeight: 420)
            #endif
        }
    }

    // INPUT VIEW (WORKS ON BOTH MAC & iOS)
    var inputSection: some View {
        HStack(spacing: 10) {
            TextField("🍕 Meal name", text: $mealName)
                .textFieldStyle(.roundedBorder)
                #if os(iOS)
                .textInputAutocapitalization(.words)
                #endif

            TextField("🔥 Calories", text: $calorieInput)
                .textFieldStyle(.roundedBorder)
                .onChange(of: calorieInput) { newValue in
                    calorieInput = newValue.filter { "0123456789".contains($0) }
                }
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
            
            // Weight & Height inputs for BMI (weight in kg, height in feet)
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    TextField("⚖️ Weight", text: $weightInput)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: weightInput) { newValue in
                            // Allow digits, dot and comma; keep only the first decimal separator
                            let filtered = newValue.filter { "0123456789.,".contains($0) }
                            // Normalize comma to dot for internal storage
                            weightInput = filtered.replacingOccurrences(of: ",", with: ".")
                        }
                    Text("kg")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 6) {
                    TextField("📏 Height", text: $heightInput)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: heightInput) { newValue in
                            // Allow digits, dot and comma; normalize to dot
                            let filtered = newValue.filter { "0123456789.,".contains($0) }
                            heightInput = filtered.replacingOccurrences(of: ",", with: ".")
                        }
                    Text("ft")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Button(action: addMeal) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24, weight: .bold))
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .disabled(mealName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || calorieInput.isEmpty)
        }
    }

    // FUNCTIONS
    func addMeal() {
        let name = mealName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, let calories = Int(calorieInput) else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            meals.append(Meal(name: name, calories: calories))
        }
        mealName = ""
        calorieInput = ""
    }

    func deleteMeal(at offsets: IndexSet) {
        meals.remove(atOffsets: offsets)
    }
}

