//8--StatisticsView
//
//  File.swift
//  Awzenha
//
//  Created by Layan Alsharif on 10/3/25.
//
import SwiftUI

// MARK: - Statistics Screen
struct StatisticsScreen2: View {
    @State private var period: String = "Weekly"
    @State private var selectedDayIndex: Int = 2
    @State private var barValues: [CGFloat] = [0.68, 0.72, 0.27, 0.18, 0.35, 0.36, 0.70]

    let days = ["M","T","W","T","F","S","S"]
    let nums = ["13","14","15","16","17","18","19"]
    let periods = ["Weekly", "Monthly", "Yearly"]

    var body: some View {
        ZStack { AppBG()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    HStack {
                        Text("Statistics")
                            .font(.donegal(26))
                            .foregroundColor(.black)
                        Spacer()
                        Menu {
                            ForEach(periods, id: \.self) { p in
                                Button(p) { period = p }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text(period).font(.donegal(14))
                                Image(systemName: "chevron.down")
                            }
                            .foregroundColor(.themePurple)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Capsule().fill(Color.themePurple.opacity(0.15)))
                        }
                    }

                    Text("October 2025")
                        .font(.donegal(14))
                        .foregroundColor(.gray)

                    // Week strip
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.black.opacity(0.04))
                        .frame(height: 74)
                        .overlay(
                            VStack(spacing: 8) {
                                HStack {
                                    ForEach(days.indices, id: \.self) { i in
                                        Text(days[i])
                                            .font(.donegal(14))
                                            .foregroundColor(Color.themePurple.opacity(0.7))
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                                HStack {
                                    ForEach(nums.indices, id: \.self) { i in
                                        ZStack {
                                            if i == selectedDayIndex {
                                                Circle().fill(Color.black).frame(width: 28, height: 28)
                                            }
                                            Text(nums[i])
                                                .font(.donegal(14))
                                                .foregroundColor(i == selectedDayIndex ? .white : .gray)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .onTapGesture { selectedDayIndex = i }
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                        )

                    // Overview
                    HStack(spacing: 12) {
                        overviewCard(icon: "flame.fill", title: "3.950", subtitle: "Cal Burnt")
                        overviewCard(icon: "timer", title: "3h 14min", subtitle: "Total Time")
                        overviewCard(icon: "dumbbell", title: "15", subtitle: "Exercises")
                    }

                    Text("Daily progress")
                        .font(.donegal(22))
                        .foregroundColor(.black)

                    HStack(alignment: .center, spacing: 24) {

                        Rings3View()
                            .frame(width: 210, height: 210)

                        VStack(alignment: .leading, spacing: 14) {
                            LegendItem(color: .ringBlue,   title: "Sleep",    subtitle: "6h 5min/8h")
                            LegendItem(color: .ringPurple, title: "Calories", subtitle: "1050/2000")
                            LegendItem(color: .ringGreen,  title: "Steps",    subtitle: "2015/6000")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                    }

                    HStack {
                        Text("Calories").font(.donegal(22))
                        Spacer()
                        Menu {
                            ForEach(periods, id: \.self) { p in
                                Button(p) { period = p }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text(period).font(.donegal(14))
                                Image(systemName: "chevron.down")
                            }
                            .foregroundColor(.themePurple)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Capsule().fill(Color.themePurple.opacity(0.15)))
                        }
                    }

                    BarsWithTooltip(values: barValues, selectedIndex: $selectedDayIndex)

                    Spacer().frame(height: 30)
                }
                .screenPadding()
                .padding(.top, 6)
            }
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 3) }
        .navigationBarHidden(true)
    }

    func overviewCard(icon: String, title: String, subtitle: String) -> some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.black.opacity(0.06)))
            .frame(height: 86)
            .overlay(
                VStack(spacing: 6) {
                    Image(systemName: icon).foregroundColor(.themePurple).opacity(0.9)
                    Text(title).font(.donegal(16)).foregroundColor(.black)
                    Text(subtitle).font(.donegal(12)).foregroundColor(.gray)
                }
            )
    }
}


// MARK: - Legend Item
struct LegendItem: View {
    let color: Color
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 10, height: 10)
                .padding(.top, 5)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.donegal(16))
                    .foregroundColor(.black)
                Text(subtitle)
                    .font(.donegal(14))
                    .foregroundColor(.gray)
            }
        }
    }
}


// MARK: - Rings
struct Rings3View: View {
    private let outer: CGFloat = 180
    private let mid:   CGFloat = 140
    private let inner: CGFloat = 100
    private let thick: CGFloat = 16

    var body: some View {
        ZStack {
            ring(diameter: outer, color: .ringBlue,   progress: 0.82, marker: true)
            ring(diameter: mid,   color: .ringPurple, progress: 0.65, marker: true)
            ring(diameter: inner, color: .ringGreen,  progress: 0.45, marker: true)
        }
    }

    @ViewBuilder
    private func ring(diameter: CGFloat, color: Color, progress: CGFloat, marker: Bool) -> some View {
        ZStack {
            Circle()
                .trim(from: 0.0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: thick, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: diameter, height: diameter)

            if marker {
                Circle()
                    .fill(color.opacity(0.95))
                    .frame(width: 12, height: 12)
                    .offset(y: -diameter / 2)
                    .rotationEffect(.degrees(Double(progress) * 360 - 90))
            }
        }
    }
}


// MARK: - Bars Chart
struct BarsWithTooltip: View {
    var values: [CGFloat]
    @Binding var selectedIndex: Int
    let labels = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: 18) {
                ForEach(values.indices, id: \.self) { i in
                    VStack(spacing: 6) {

                        // الرقم الأفقي الواضح لكل عمود
                        if selectedIndex == i {
                            BarValueLabel(value: Int(values[i] * 1000))
                                .transition(.opacity)
                        }

                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.themePurple.opacity(0.15))
                                .frame(width: 24, height: 130)

                            RoundedRectangle(cornerRadius: 8)
                                .fill(i == selectedIndex ? Color.ringPurple : Color.themePurple)
                                .frame(width: 24, height: max(10, 130 * values[i]))
                        }
                        .onTapGesture { selectedIndex = i }
                    }
                }
            }

            HStack(spacing: 14) {
                ForEach(labels.indices, id: \.self) { i in
                    Text(labels[i])
                        .font(.donegal(13))
                        .foregroundColor(i == selectedIndex ? .ringPurple : .gray)
                        .frame(width: 34, alignment: .center)
                }
            }
        }
    }
}

// لابل الرقم (أفقي وواضح)
struct BarValueLabel: View {
    let value: Int

    var body: some View {
        Text("\(value)")
            .font(.donegal(12))
            .fontWeight(.medium)
            .foregroundColor(.themePurple)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.themePurple.opacity(0.25), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
            )
    }
}
