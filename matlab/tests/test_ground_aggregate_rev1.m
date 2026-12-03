classdef test_ground_aggregate_rev1 < matlab.unittest.TestCase
    %TEST_GROUND_AGGREGATE_REV1 Checks of the per-realization power shares returned by ground_aggregate_rev1.

    methods (TestClassSetup)
        function add_path(tc)
            here = fileparts(mfilename('fullpath'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..')));
        end
    end

    methods (Test)
        function shares_add_to_one(tc)
            % top_p holds the 20 largest single-device shares of each realization's total
            % (inner devices plus the outer-annulus mean); rest_share is everything else.
            % By construction sum(top_p, 2) + rest_share = 1 exactly, top_share = top_p(:, 1),
            % and the shares are sorted largest first.
            pop = struct('name', "h", 'density_per_km2', 0.8, 'building', "");
            o = ground_aggregate_rev1("fss", pop, n_iter = 50, seed = 1);
            tc.verifyEqual(sum(o.top_p, 2) + o.rest_share, ones(50, 1), 'AbsTol', 1e-12);
            tc.verifyEqual(o.top_share, o.top_p(:, 1));
            tc.verifyTrue(all(o.top_share >= 0 & o.top_share <= 1));
            tc.verifyTrue(all(diff(o.top_p, 1, 2) <= 0, 'all'));
            tc.verifySize(o.top_p, [50 20]);
        end

        function empty_inner_disk_is_all_outer(tc)
            % Density 1e-6/km^2 in a 5 km disk: expected inner count 1e-6 * pi * 25 = 7.9e-5,
            % so with 5 iterations P(any inner device) = 4e-4. Expected: no device shares
            % (top_share = 0) and rest_share = 1 (the outer mean is the whole total).
            pop = struct('name', "h", 'density_per_km2', 1e-6, 'building', "");
            o = ground_aggregate_rev1("fss", pop, n_iter = 5, seed = 1);
            tc.verifyEqual(o.top_share, zeros(5, 1));
            tc.verifyEqual(o.rest_share, ones(5, 1), 'AbsTol', 1e-12);
        end
    end
end
