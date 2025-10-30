import SwiftUI
import SwiftData

struct TripListView: View {
    @Query(sort: \Trip.creationDate, order: .reverse) private var trips: [Trip]
    
    @Environment(\.modelContext) private var modelContext
    @State private var isShowingCreateTrip = false

    var body: some View {
        NavigationView {
            Group {
                if trips.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "figure.hiking")
                            .font(.system(size: 40))
                            .foregroundColor(.accentColor)
                        Text("Немає подорожей")
                            .font(.headline)
                        Text("Натисніть '+' щоб створити першу подорож.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(trips) { trip in  // ← Можна прибрати id: \.id
                            NavigationLink(destination: TripDetailView(trip: trip)) {
                                HStack {
                                    Image(systemName: trip.themeIcon)
                                        .font(.title3)
                                        .foregroundColor(.accentColor)
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading) {
                                        Text(trip.name)
                                            .font(.headline)
                                        Text("Учасники: \(trip.participants.count)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .overlay(alignment: .trailing) {
                                    if trip.isCompleted {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .padding(.trailing, 10)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteTrip)
                    }
                }
            }
            .navigationTitle("Мої Подорожі")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isShowingCreateTrip = true }) {
                        Image(systemName: "plus")
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { /* TODO: Add settings action */ }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isShowingCreateTrip) {
                CreateTripView()
            }
        }
    }

    private func deleteTrip(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                let tripToDelete = trips[index]
                modelContext.delete(tripToDelete)
            }
        }
    }
}

#Preview {
    TripListView()
        .modelContainer(for: [Trip.self, Expense.self], inMemory: true)
}
