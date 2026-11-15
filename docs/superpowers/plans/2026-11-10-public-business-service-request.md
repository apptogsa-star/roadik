# Public business profile and service requests

## Goal

Extend the existing mobile public business profile into a useful mock customer journey: show a localized business description and service catalog, then open a request form shaped by the chosen service type. Keep existing dark Roadik styling, routing, mock repository, and Arabic/English localization. No API or real upload work is included.

## Approach

Keep this as an extension of `SellerProfileScreen`, with a small domain model for localized mock offerings and request kinds. The screen already owns the route and saves requests through `MerchantDemoCubit`; adding a separate feature stack would duplicate that flow. Each service card opens the request form with that service selected. Vehicle, roadside, appointment, and general service requests show their relevant fields.

## Work

1. Add a widget test proving a vehicle business can choose a viewing service and sees vehicle, date, and time inputs.
2. Add localized mock offering data grouped by business category.
3. Extend the profile with description, rating context, service catalog cards, and the category-specific request form; save a chosen service plus entered details to the existing mock lead flow.
4. Run the focused test, full Flutter tests, and targeted analysis; inspect for layout overflow at narrow phone width.
