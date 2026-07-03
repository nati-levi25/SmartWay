"use client";

import Link from "next/link";
import { use, useEffect, useState } from "react";

const API_URL =
  process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:3001/api/v1";

interface VenueAddress {
  street: string;
  city: string;
  country: string;
  postalCode?: string;
}

interface Venue {
  id: string;
  name: string;
  type: string;
  address: VenueAddress;
  timezone: string;
  isActive: boolean;
}

interface Floor {
  id: string;
  venueId: string;
  level: number;
  name: string;
  nameI18n: Record<string, string>;
  floorPlanUrl?: string;
  isActive: boolean;
  sortOrder: number;
}

interface Poi {
  id: string;
  venueId: string;
  floorId: string;
  name: string;
  category: string;
  isSearchable: boolean;
  isPromoted: boolean;
  sortOrder: number;
}

interface PageData {
  venue: Venue;
  floors: Floor[];
  poisByFloor: Record<string, Poi[]>;
}

export default function VenueDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = use(params);
  const [data, setData] = useState<PageData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [activeFloorId, setActiveFloorId] = useState<string | null>(null);

  useEffect(() => {
    const controller = new AbortController();

    async function load() {
      try {
        const [venueRes, floorsRes] = await Promise.all([
          fetch(`${API_URL}/venues/${id}`, { signal: controller.signal }),
          fetch(`${API_URL}/venues/${id}/floors`, { signal: controller.signal }),
        ]);

        if (!venueRes.ok)
          throw new Error(`Venue fetch failed: HTTP ${venueRes.status}`);
        if (!floorsRes.ok)
          throw new Error(`Floors fetch failed: HTTP ${floorsRes.status}`);

        const venueBody = (await venueRes.json()) as { data: Venue };
        const floorsBody = (await floorsRes.json()) as { data: Floor[] };

        const floors = floorsBody.data;
        const poisByFloor: Record<string, Poi[]> = {};

        await Promise.all(
          floors.map(async (floor) => {
            const poisRes = await fetch(`${API_URL}/floors/${floor.id}/pois`, {
              signal: controller.signal,
            });
            if (poisRes.ok) {
              const poisBody = (await poisRes.json()) as { data: Poi[] };
              poisByFloor[floor.id] = poisBody.data;
            } else {
              poisByFloor[floor.id] = [];
            }
          }),
        );

        setData({ venue: venueBody.data, floors, poisByFloor });
        if (floors.length > 0) {
          const ground = floors.find((f) => f.level === 0) ?? floors[0];
          setActiveFloorId(ground.id);
        }
      } catch (e: unknown) {
        if ((e as { name?: string }).name !== "AbortError") {
          setError(e instanceof Error ? e.message : "Failed to load venue");
        }
      } finally {
        setLoading(false);
      }
    }

    void load();
    return () => controller.abort();
  }, [id]);

  if (loading) {
    return (
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <p className="text-zinc-500">Loading…</p>
      </div>
    );
  }

  if (error ?? !data) {
    return (
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <Link
          href="/venues"
          className="text-sm text-blue-600 hover:underline mb-4 block"
        >
          ← Back to Venues
        </Link>
        <p className="text-red-600">Error: {error ?? "Unknown error"}</p>
      </div>
    );
  }

  const { venue, floors, poisByFloor } = data;
  const activeFloor = floors.find((f) => f.id === activeFloorId);
  const activePois = activeFloorId ? (poisByFloor[activeFloorId] ?? []) : [];

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
      <div>
        <Link href="/venues" className="text-sm text-blue-600 hover:underline">
          ← Venues
        </Link>
        <div className="mt-2 flex items-center gap-3">
          <h1 className="text-2xl font-semibold text-zinc-900">{venue.name}</h1>
          <span
            className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${
              venue.isActive
                ? "bg-green-100 text-green-800"
                : "bg-zinc-100 text-zinc-600"
            }`}
          >
            {venue.isActive ? "Active" : "Inactive"}
          </span>
        </div>
        <p className="mt-1 text-sm text-zinc-500 capitalize">
          {venue.type} · {venue.address.city}, {venue.address.country} ·{" "}
          {venue.timezone}
        </p>
      </div>

      {floors.length > 0 && (
        <div className="bg-white rounded-lg border border-zinc-200 p-4">
          <h2 className="text-sm font-medium text-zinc-700 mb-3">
            Floors ({floors.length})
          </h2>
          <div className="flex gap-2 flex-wrap">
            {floors.map((floor) => (
              <button
                key={floor.id}
                onClick={() => setActiveFloorId(floor.id)}
                className={`px-3 py-1.5 rounded-md text-sm font-medium transition-colors ${
                  floor.id === activeFloorId
                    ? "bg-blue-600 text-white"
                    : "bg-zinc-100 text-zinc-700 hover:bg-zinc-200"
                }`}
              >
                {floor.name}
              </button>
            ))}
          </div>
        </div>
      )}

      {activeFloor && (
        <div className="bg-white rounded-lg border border-zinc-200">
          <div className="px-4 py-3 border-b border-zinc-100 flex items-center justify-between">
            <h2 className="font-medium text-zinc-900">
              {activeFloor.name}
              <span className="ml-2 text-xs text-zinc-400 font-normal">
                Level {activeFloor.level}
              </span>
            </h2>
            <span
              className={`text-xs ${activeFloor.isActive ? "text-green-600" : "text-zinc-400"}`}
            >
              {activeFloor.isActive ? "Active" : "Inactive"}
            </span>
          </div>

          {activePois.length === 0 ? (
            <p className="px-4 py-6 text-sm text-zinc-400">
              No POIs on this floor.
            </p>
          ) : (
            <table className="min-w-full divide-y divide-zinc-100">
              <thead className="bg-zinc-50">
                <tr>
                  <th className="px-4 py-2 text-left text-xs font-medium text-zinc-500 uppercase tracking-wider">
                    POI Name
                  </th>
                  <th className="px-4 py-2 text-left text-xs font-medium text-zinc-500 uppercase tracking-wider">
                    Category
                  </th>
                  <th className="px-4 py-2 text-left text-xs font-medium text-zinc-500 uppercase tracking-wider">
                    Searchable
                  </th>
                  <th className="px-4 py-2 text-left text-xs font-medium text-zinc-500 uppercase tracking-wider">
                    Promoted
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-zinc-50">
                {activePois.map((poi) => (
                  <tr key={poi.id} className="hover:bg-zinc-50">
                    <td className="px-4 py-3 text-sm font-medium text-zinc-900">
                      {poi.name}
                    </td>
                    <td className="px-4 py-3 text-sm text-zinc-600 capitalize">
                      {poi.category}
                    </td>
                    <td className="px-4 py-3 text-sm">
                      {poi.isSearchable ? (
                        <span className="text-green-600">✓</span>
                      ) : (
                        <span className="text-zinc-300">—</span>
                      )}
                    </td>
                    <td className="px-4 py-3 text-sm">
                      {poi.isPromoted ? (
                        <span className="text-amber-600">★</span>
                      ) : (
                        <span className="text-zinc-300">—</span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      )}
    </div>
  );
}
